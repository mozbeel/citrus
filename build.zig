const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});

    const optimize = b.standardOptimizeOption(.{});

    const root = b.addModule("citrus", .{
        .root_source_file = b.path("src/root.zig"),

        .target = target,
    });

    const root_tests_mod = b.addModule("citrus_tests", .{
        .root_source_file = b.path("src/tests/root.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "citrus", .module = root },
        },
    });

    const mod_tests = b.addTest(.{
        .root_module = root_tests_mod,
    });

    const run_mod_tests = b.addRunArtifact(mod_tests);

    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_mod_tests.step);
}
