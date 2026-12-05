const std = @import("std");

const Day = @import("lib/aoc.zig").Day;
const Part = @import("lib/aoc.zig").Part;

pub fn main(init: std.process.Init) !void {
    var day = try Day.init(init, 5, solve);
    defer day.deinit();
    try day.solve();
}

const Op = enum {
    append,
    mul,
    div,
    oct,
    swap,
};

const Button = struct {
    op: Op,
    value: u64 = 0,
    swap: u64 = 0,

    fn init(word: []u8) Button {
        const first = word[1];
        return switch (first) {
            '0'...'9' => if (word[2] != '-')
                .{ .op = .append, .value = first - '0' }
            else
                .{ .op = .swap, .value = first - '0', .swap = word[4] - '0' },
            '*' => .{ .op = .mul, .value = word[2] - '0' },
            '/' => .{ .op = .div, .value = word[2] - '0' },
            'o' => .{ .op = .oct },
            'b' => .{ .op = .div, .value = 10 },
            else => unreachable,
        };
    }

    fn press(self: *const Button, input: u64) !u64 {
        return switch (self.op) {
            .append => input * 10 + self.value,
            .mul => input * self.value,
            .div => input / self.value,
            .oct => {
                var buf: [@bitSizeOf(u64) + 1]u8 = undefined;
                const str = try std.fmt.bufPrint(&buf, "{o}", .{input});
                return try std.fmt.parseInt(u64, str, 10);
            },
            .swap => {
                var buf: [@bitSizeOf(u64) + 1]u8 = undefined;
                const str = try std.fmt.bufPrint(&buf, "{d}", .{input});
                std.mem.replaceScalar(u8, str, @as(u8, @intCast(self.value)) + '0', @as(u8, @intCast(self.swap)) + '0');
                return try std.fmt.parseInt(u64, str, 10);
            },
        };
    }
};

const Set = std.AutoHashMap(u64, void);

fn exploreOne(buttons: []const Button, results: *Set, value: u64, current_count: usize) !void {
    if (current_count == 3) return;

    for (buttons) |button| {
        const result = try button.press(value);
        try results.put(result, {});
        try exploreOne(buttons, results, result, current_count + 1);
    }
}

fn exploreTwo(buttons: []const Button, results: *Set, value: u64) !void {
    for (buttons) |button| {
        const result = try button.press(value);
        if (result > 9999) continue;
        if ((try results.getOrPut(result)).found_existing) continue;
        try exploreTwo(buttons, results, result);
    }
}

fn solve(reader: *std.Io.Reader, part: Part) !u64 {
    var arena: std.heap.ArenaAllocator = .init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    var results: Set = .init(allocator);

    var buf: [10]Button = undefined;
    var buf_len: usize = 0;

    while (try reader.takeDelimiter(' ')) |word| {
        buf[buf_len] = .init(word);
        buf_len += 1;
    }

    const buttons = buf[0..buf_len];
    if (part == .one) {
        try exploreOne(buttons, &results, 0, 0);
    } else {
        try exploreTwo(buttons, &results, 0);
    }

    var it = results.keyIterator();
    var result: u64 = 0;
    while (it.next()) |r| result += r.*;
    return result;
}

const test_input = "[9] [*9] [/2] [1->9] [oct] [bksp]\n";

test "part 1" {
    var reader = std.Io.Reader.fixed(test_input);
    try std.testing.expectEqual(4268, try solve(&reader, .one));
}

test "part 2" {
    var reader = std.Io.Reader.fixed(test_input);
    try std.testing.expectEqual(35332647, try solve(&reader, .two));
}
