const std = @import("std");

pub const Input = struct {
    day: u8,
    io: std.Io,
    file: ?std.Io.File = null,

    pub fn init(init_: std.process.Init, day: u8) !Input {
        return .{
            .day = day,
            .io = init_.io,
            .file = try bootstrap(init_, day),
        };
    }

    pub fn deinit(self: *Input) void {
        if (self.file) |file| {
            file.close(self.io);
        }
    }

    pub fn reader(self: *Input, buf: []u8) !std.Io.File.Reader {
        if (self.file) |file| {
            return file.reader(self.io, buf);
        }
        return error.MissingInputFile;
    }
};

pub fn bootstrap(init_: std.process.Init, day: u8) !std.Io.File {
    const io = init_.io;
    const cwd = std.Io.Dir.cwd();
    try cwd.createDirPath(io, "inputs");

    var buf: [16]u8 = undefined;
    const file_name = try std.fmt.bufPrint(&buf, "inputs/{d}", .{day});

    if (cwd.openFile(io, file_name, .{ .mode = .read_only })) |file| {
        return file;
    } else |err| switch (err) {
        error.FileNotFound => return getInput(init_, day), // Continue to download
        else => return err,
    }
}

pub fn getInput(init_: std.process.Init, day: u8) !std.Io.File {
    std.debug.print("Fetching input for day {d}\n", .{day});

    const io = init_.io;
    const allocator = init_.gpa;
    const cwd = std.Io.Dir.cwd();

    const token = init_.environ_map.get("AOC_SESSION") orelse
        return error.MissingToken;

    const file_name = try std.fmt.allocPrint(allocator, "inputs/{d}", .{day});
    defer allocator.free(file_name);

    const file = try cwd.createFile(io, file_name, .{});
    defer file.close(io);

    var write_buffer: [4096]u8 = undefined;
    var file_writer = file.writer(io, &write_buffer);

    var client: std.http.Client = .{ .allocator = allocator, .io = io };
    defer client.deinit();

    const url = try std.fmt.allocPrint(
        allocator,
        "https://adventofcode.com/2026/day/{d}/input",
        .{day},
    );
    defer allocator.free(url);

    const cookie = try std.fmt.allocPrint(allocator, "session={s}", .{token});
    defer allocator.free(cookie);

    const opts: std.http.Client.FetchOptions = .{
        .method = .GET,
        .location = .{ .url = url },
        .response_writer = &file_writer.interface,
        .extra_headers = &.{
            .{ .name = "Cookie", .value = cookie },
        },
    };

    const response = try client.fetch(opts);
    try file_writer.interface.flush();
    if (response.status != .ok) {
        std.log.debug("Failed to get input: {any}", .{response.status});
        return error.GetInput;
    }

    std.debug.print("Input fetched\n", .{});
    return cwd.openFile(io, file_name, .{ .mode = .read_only });
}
