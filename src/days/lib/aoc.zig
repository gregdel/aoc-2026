const std = @import("std");

const Input = @import("input.zig").Input;

pub const Part = enum { one, two };

pub const Day = struct {
    day: u8,
    io: std.Io,
    input: Input,
    solveFn: *const fn (*std.Io.Reader, Part) anyerror!u64,

    pub fn init(init_: std.process.Init, day: u8, solveFn: *const fn (*std.Io.Reader, Part) anyerror!u64) !Day {
        return .{
            .day = day,
            .io = init_.io,
            .input = try Input.init(init_, day),
            .solveFn = solveFn,
        };
    }

    pub fn deinit(self: *Day) void {
        self.input.deinit();
    }

    pub fn solve(self: *Day) !void {
        var buf: [4096]u8 = undefined;
        var file_reader = try self.input.reader(&buf);

        const timer_one_start = std.Io.Timestamp.now(self.io, .awake);
        const one = try self.solveFn(&file_reader.interface, .one);
        const timer_one_end = std.Io.Timestamp.now(self.io, .awake);

        try file_reader.seekTo(0);

        const timer_two_start = std.Io.Timestamp.now(self.io, .awake);
        const two = try self.solveFn(&file_reader.interface, .two);
        const timer_two_end = std.Io.Timestamp.now(self.io, .awake);

        std.debug.print(
            \\Parts
            \\ 1 — [{d: >4}ms] {d}
            \\ 2 — [{d: >4}ms] {d}
            \\
        , .{
            @as(u64, @intCast(timer_one_start.durationTo(timer_one_end).toMilliseconds())),
            one,
            @as(u64, @intCast(timer_two_start.durationTo(timer_two_end).toMilliseconds())),
            two,
        });
    }
};
