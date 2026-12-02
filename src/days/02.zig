const std = @import("std");

const Day = @import("lib/aoc.zig").Day;
const Part = @import("lib/aoc.zig").Part;

pub fn main(init: std.process.Init) !void {
    var day = try Day.init(init, 2, solve);
    defer day.deinit();
    try day.solve();
}

const Waypoint = enum(u3) {
    red,
    orange,
    yellow,
    green,
    blue,
    violet,

    fn fromChar(char: u8) !@This() {
        return switch (char) {
            'r' => .red,
            'o' => .orange,
            'y' => .yellow,
            'g' => .green,
            'b' => .blue,
            'v' => .violet,
            else => error.InvalidChar,
        };
    }

    fn toChar(self: @This()) u8 {
        return @tagName(self)[0];
    }

    fn dist(self: @This(), other: @This()) u64 {
        if (self == other) return 6;
        const s = @backingInt(self);
        const o = @backingInt(other);
        return if (s < o) o - s else 6 - (s - o);
    }
};

fn nextWaypoint(remaining: std.EnumSet(Waypoint), current: Waypoint) ?Waypoint {
    var next: ?Waypoint = null;
    var max: u64 = 0;
    var it = remaining.iterator();
    while (it.next()) |w| {
        const d = current.dist(w);
        if (d > max) {
            max = d;
            next = w;
        }
    }

    return next;
}

fn optimize(input: []u8) !void {
    var remaining: std.EnumSet(Waypoint) = .full;
    var i: usize = 0;
    var current: Waypoint = .red;
    var candidate = nextWaypoint(remaining, current) orelse return error.NoWaypoint;

    while (i + 1 < input.len) {
        const found = std.mem.findScalarPos(u8, input, i, candidate.toChar());
        if (found) |next_i| {
            std.mem.swap(u8, &input[next_i], &input[i]);
            current = candidate;
            i += 1;
        } else {
            remaining.remove(candidate);
            candidate = nextWaypoint(remaining, current) orelse return error.NoWaypoint;
        }
    }
}

fn solve(reader: *std.Io.Reader, part: Part) !u64 {
    var distance: u64 = 0;

    var current: Waypoint = .red;
    const line = try reader.takeDelimiter('\n') orelse return error.EmptyInput;

    if (part == .two) try optimize(line);
    for (line) |c| {
        const next: Waypoint = try .fromChar(c);
        distance += current.dist(next);
        current = next;
    }

    return distance;
}

const test_input = "vrvbvg";

test "tests part 1" {
    var reader = std.Io.Reader.fixed(test_input);
    try std.testing.expectEqual(21, try solve(&reader, .one));
}

test "tests part 2" {
    var reader = std.Io.Reader.fixed(test_input);
    try std.testing.expectEqual(33, try solve(&reader, .two));
}
