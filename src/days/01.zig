const std = @import("std");

const Day = @import("lib/aoc.zig").Day;
const Part = @import("lib/aoc.zig").Part;

pub fn main(init: std.process.Init) !void {
    var day = try Day.init(init, 1, solve);
    defer day.deinit();
    try day.solve();
}

fn byCountDesc(counts: *const [1000]u16, a: u16, b: u16) bool {
    return counts[a] > counts[b];
}

fn solve(reader: *std.Io.Reader, part: Part) !u64 {
    var counts: [1000]u16 = @splat(0);
    while (try reader.takeDelimiter('\n')) |line| {
        counts[try std.fmt.parseInt(u16, line, 10)] += 1;
    }

    var n: usize = 0;
    var set: [1000]u16 = undefined;
    for (counts, 0..) |value, key| {
        if (value == 0) continue;
        set[n] = @intCast(key);
        n += 1;
    }
    const seen = set[0..n];
    std.mem.sort(u16, seen, &counts, byCountDesc);

    const picked = switch (part) {
        .one => seen[0..3],
        .two => seen[n - 3 ..],
    };

    var result: u64 = 1;
    for (picked) |v| result *= v;
    return result;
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
    try std.testing.expectEqual(186276, try solve(&reader, .one));
}

test "tests part 2" {
    var reader = std.Io.Reader.fixed(test_input);
    try std.testing.expectEqual(193050, try solve(&reader, .two));
}
