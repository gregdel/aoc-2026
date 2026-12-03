const std = @import("std");

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{
        .default_target = .{ .abi = .musl },
    });
    const optimize = b.standardOptimizeOption(.{});

    const day = b.option(u8, "day", "Day to run") orelse 0;
    const part = b.option(u8, "part", "Part to test (all parts if omitted)");

    const exe = b.addExecutable(.{
        .name = "aoc",
        .root_module = b.createModule(.{
            .root_source_file = b.path(b.fmt("src/days/{d:0>2}.zig", .{day})),
            .target = target,
            .optimize = optimize,
        }),
    });

    b.installArtifact(exe);

    const run_step = b.step("run", "Run the app");

    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);

    run_cmd.step.dependOn(b.getInstallStep());

    const filters: []const []const u8 = if (part) |p| &.{b.fmt("part {d}", .{p})} else &.{};

    const exe_tests = b.addTest(.{
        .root_module = exe.root_module,
        .filters = filters,
    });

    const run_exe_tests = b.addRunArtifact(exe_tests);

    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_exe_tests.step);
}
