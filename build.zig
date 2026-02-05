const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // Check environment for ANDROID_HOME
    const android_home = std.process.getEnvVarOwned(b.allocator, "ANDROID_HOME") catch null;
    const has_android_sdk = android_home != null;

    // Option: --no-apk (default true if no SDK found)
    const no_apk = b.option(bool, "no-apk", "Skip Android APK build steps (default: true if ANDROID_HOME missing)") orelse !has_android_sdk;

    if (!no_apk and !has_android_sdk) {
        std.debug.print("ERROR: Android SDK not found (ANDROID_HOME missing). Install NDK or use 'zig build --no-apk'\n", .{});
        // We don't exit here to allow listing steps, but the build might fail later if we try to use it.
        // For strictness, we could: std.process.exit(1);
    } else if (no_apk) {
        if (!has_android_sdk) {
            std.debug.print("NOTE: ANDROID_HOME not found. Defaulting to --no-apk=true. Android build skipped.\n", .{});
        } else {
             std.debug.print("NOTE: --no-apk=true specified. Android build skipped.\n", .{});
        }
    }

    const exe = b.addExecutable(.{
        .name = "Z-Runner",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        }),
    });
    
    // NOTE: This assumes the user will 'zig fetch --save' the raylib-zig dependency
    // and adds it to build.zig.zon. For this initial setup, we prepare the hooks.
    if (b.lazyDependency("raylib-zig", .{
        .target = target,
        .optimize = optimize,
    })) |raylib_dep| {
        const raylib_artifact = raylib_dep.artifact("raylib");
        exe.linkLibrary(raylib_artifact);
        
        const raylib_mod = raylib_dep.module("raylib");
        exe.root_module.addImport("raylib", raylib_mod);
    } else {
        // Fallback or warning if dependency is missing (User will need to run fetch)
    }

    b.installArtifact(exe);

    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());

    if (b.args) |args| {
        run_cmd.addArgs(args);
    }

    const run_step = b.step("run", "Run the app");
    run_step.dependOn(&run_cmd.step);

    // --- Unit Tests Step ---
    const unit_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/tests.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });

    const run_unit_tests = b.addRunArtifact(unit_tests);
    const test_step = b.step("test", "Run unit tests");
    test_step.dependOn(&run_unit_tests.step);
}
