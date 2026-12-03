const std = @import("std");

const Day = @import("lib/aoc.zig").Day;
const Part = @import("lib/aoc.zig").Part;

const Map = @import("lib/map.zig").Map;
const Vector = @import("lib/map.zig").Vector;
const Direction = @import("lib/map.zig").Direction;
const Point = @import("lib/map.zig").Point;

pub fn main(init: std.process.Init) !void {
    var day = try Day.init(init, 3, solve);
    defer day.deinit();
    try day.solve();
}

fn isSquare(map: *Map, top_left: Point, top_right: Point) bool {
    if (!top_right.is('#')) return false;

    const vec: Vector = .from(top_left, top_right);
    const swap_vec: Vector = vec.rotate90Clockwise();

    const bottom_left = map.getVec(top_left, swap_vec) orelse return false;
    const bottom_right = map.getVec(top_right, swap_vec) orelse return false;
    return bottom_left.is('#') and bottom_right.is('#');
}

fn explore(map: *Map, top_left: Point, exploreHeight: bool) u64 {
    var found: u64 = 0;
    const y_min, const y_max = if (exploreHeight) .{ top_left.y, map.height } else .{ top_left.y, top_left.y + 1 };
    for (top_left.x + 1..map.width) |x| {
        for (y_min..y_max) |y| {
            const candidate = map.get(x, y) orelse continue;
            if (isSquare(map, top_left, candidate)) found += 1;
        }
    }

    return found;
}

fn solve(reader: *std.Io.Reader, part: Part) !u64 {
    var arena: std.heap.ArenaAllocator = .init(std.heap.page_allocator);
    defer arena.deinit();

    const allocator = arena.allocator();

    var map: Map = try .init(allocator, reader);
    defer map.deinit();

    var found: u64 = 0;
    var it = map.iterator();
    while (it.next()) |top_left| {
        if (!top_left.is('#')) continue;
        found += explore(&map, top_left, part == .two);
    }

    return found;
}

const test_input =
    \\#######
    \\#######
    \\#######
    \\#######
    \\#######
    \\#######
    \\#######
;

test "part 1" {
    var reader = std.Io.Reader.fixed(test_input);
    try std.testing.expectEqual(91, try solve(&reader, .one));
}

test "part 2" {
    var reader = std.Io.Reader.fixed(test_input);
    try std.testing.expectEqual(196, try solve(&reader, .two));
}
