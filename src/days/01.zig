const std = @import("std");

const Day = @import("lib/aoc.zig").Day;
const Part = @import("lib/aoc.zig").Part;

pub fn main(init: std.process.Init) !void {
    var day = try Day.init(init, 1, solve);
    defer day.deinit();
    try day.solve();
}

const kv = struct {
    key: u16,
    value: u16,

    fn lessThan(_: void, a: @This(), b: @This()) bool {
        return a.value > b.value;
    }
};

fn computeResult(items: []const kv, a: usize, b: usize, c: usize) u64 {
    return @as(u64, items[a].key) * @as(u64, items[b].key) * @as(u64, items[c].key);
}

fn solve(reader: *std.Io.Reader, part: Part) !u64 {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();

    const allocator = arena.allocator();

    var map: std.AutoHashMap(u16, u16) = .init(allocator);
    defer map.deinit();

    while (try reader.takeDelimiter('\n')) |line| {
        const key = try std.fmt.parseInt(u16, line, 10);
        const value = map.get(key) orelse 0;
        try map.put(key, value + 1);
    }

    var list: std.ArrayList(kv) = try .initCapacity(allocator, map.count());
    defer list.deinit(allocator);

    var it = map.iterator();
    while (it.next()) |entry| {
        list.appendAssumeCapacity(.{ .key = entry.key_ptr.*, .value = entry.value_ptr.* });
    }
    std.mem.sort(kv, list.items, {}, kv.lessThan);

    const last = list.items.len;

    return switch (part) {
        .one => return computeResult(list.items, 0, 1, 2),
        .two => return computeResult(list.items, last - 1, last - 2, last - 3),
    };
}

const test_input =
    \\57
    \\57
    \\55
    \\57
    \\76
    \\78
    \\57
    \\45
    \\43
    \\78
    \\43
    \\76
    \\43
    \\78
    \\57
    \\45
    \\57
    \\76
    \\43
    \\43
    \\76
;

test "tests part 1" {
    var reader = std.Io.Reader.fixed(test_input);
    const one = try solve(&reader, .one);
    try std.testing.expectEqual(186276, one);
}

test "tests part 2" {
    var reader = std.Io.Reader.fixed(test_input);
    const one = try solve(&reader, .two);
    try std.testing.expectEqual(193050, one);
}
