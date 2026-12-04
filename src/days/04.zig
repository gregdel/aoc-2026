const std = @import("std");

const Day = @import("lib/aoc.zig").Day;
const Part = @import("lib/aoc.zig").Part;

fn BarCode(comptime cap: usize) type {
    return struct {
        const Self = @This();

        data: [cap]?Color = undefined,
        len: usize = 0,

        fn append(self: *Self, input: []const u8) !void {
            if (self.len + input.len > cap) return error.TooLong;
            for (input, self.data[self.len..][0..input.len]) |c, *d| d.* = try Color.fromChar(c);
            self.len += input.len;
        }

        fn colors(self: *const Self) []const ?Color {
            return self.data[0..self.len];
        }

        pub fn format(self: *const Self, writer: *std.Io.Writer) std.Io.Writer.Error!void {
            for (self.colors()) |mc| try writer.writeByte(if (mc) |c| c.toChar() else '?');
        }

        fn mayHaveInsCount(self: *const Self, count: usize) bool {
            const bar_code = self.colors();
            for (0..count) |candidate_index| {
                var candidate = bar_code[candidate_index];
                var i = candidate_index + count;
                while (i < bar_code.len) : (i += count) {
                    const other = bar_code[i];
                    if (other == null) continue;
                    if (candidate == null) candidate = other;
                    if (candidate.? != other.?) return false;
                }
            }

            return true;
        }

        pub fn minIns(self: *const Self) usize {
            for (1..self.len + 1) |i| {
                if (self.mayHaveInsCount(i)) return i;
            }
            return 0;
        }
    };
}

const Color = enum {
    red,
    orange,
    yellow,
    green,
    blue,
    violet,

    fn fromChar(char: u8) !?Color {
        return switch (char) {
            'r' => .red,
            'o' => .orange,
            'y' => .yellow,
            'g' => .green,
            'b' => .blue,
            'v' => .violet,
            '?' => null,
            else => error.InvalidChar,
        };
    }

    fn toChar(self: Color) u8 {
        return @tagName(self)[0];
    }
};

pub fn main(init: std.process.Init) !void {
    var day = try Day.init(init, 4, solve);
    defer day.deinit();
    try day.solve();
}

fn solve(reader: *std.Io.Reader, part: Part) !u64 {
    switch (part) {
        .one => {
            var result: u64 = 0;
            while (try reader.takeDelimiter('\n')) |line| {
                var barcode: BarCode(10) = .{};
                try barcode.append(line);
                result += barcode.minIns();
            }
            return result;
        },
        .two => {
            var barcode: BarCode(20_000) = .{};
            while (try reader.takeDelimiter('\n')) |line| try barcode.append(line);
            return barcode.minIns();
        },
    }
}

const test_input_1 =
    \\rgbrgbrgbr
    \\?rv
    \\o??v???y
    \\??bg?v??
    \\??b?????
    \\???
;

const test_input_2 =
    \\rro??
    \\?g
    \\?g???
    \\??r?????
    \\??g?
    \\??
    \\yy?v?o
    \\???v
    \\b?g??
    \\?y??v?or
    \\????r?o
    \\??
    \\?????
    \\?r??v?r
;

test "part 1" {
    var reader = std.Io.Reader.fixed(test_input_1);
    try std.testing.expectEqual(16, try solve(&reader, .one));
}

test "part 2" {
    var reader = std.Io.Reader.fixed(test_input_2);
    try std.testing.expectEqual(16, try solve(&reader, .two));
}
