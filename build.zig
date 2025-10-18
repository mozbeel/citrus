const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});

    const optimize = b.standardOptimizeOption(.{});

    const volk = b.dependency("volk", .{});
    const volk_c = volk.path("volk.c");
    const volk_include = volk.path("");

    const vulkan_headers = b.dependency("vulkan_headers", .{});
    const vulkan_headers_include = vulkan_headers.path("include");
    // const vulkan_registry = vulkan_headers.path("registry/vk.xml");

    // const vulkan = b.dependency("vulkan", .{
    //     .registry = vulkan_registry,
    // }).module("vulkan-zig");

    const vulkan = b.addModule("vulkan", .{
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });

    vulkan.addCSourceFile(.{
        .file = volk_c,
        .language = .c,
        .flags = &.{"-std=c89"},
    });

    vulkan.addIncludePath(volk_include);
    vulkan.addIncludePath(vulkan_headers_include);

    const root = b.addModule("citrus", .{
        .root_source_file = b.path("src/root.zig"),

        .target = target,
        .optimize = optimize,

        .imports = &.{
            .{ .name = "vulkan", .module = vulkan },
        },
    });

    root.addIncludePath(volk_include);
    root.addIncludePath(vulkan_headers_include);

    const lib = b.addLibrary(.{
        .name = "citrus",
        .root_module = root,
        .linkage = .static,
    });

    const install_lib = b.addInstallArtifact(lib, .{});

    const size_step = b.step("size", "Make library for checking size");
    size_step.dependOn(&install_lib.step);

    const sdl = b.dependency("sdl", .{ .target = target, .optimize = optimize });
    const sdl_lib = sdl.artifact("SDL3");

    const root_tests_mod = b.addModule("citrus_tests", .{
        .root_source_file = b.path("src/tests/root.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "citrus", .module = root },
        },
    });
    root_tests_mod.linkLibrary(sdl_lib);

    root_tests_mod.addIncludePath(volk_include);
    root_tests_mod.addIncludePath(vulkan_headers_include);

    const mod_tests = b.addTest(.{
        .root_module = root_tests_mod,
    });
    mod_tests.linkSystemLibrary("c");

    const run_mod_tests = b.addRunArtifact(mod_tests);

    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_mod_tests.step);
}
