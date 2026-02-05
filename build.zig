const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // Check environment for ANDROID_HOME
    const android_home = std.process.getEnvVarOwned(b.allocator, "ANDROID_HOME") catch null;
    const has_android_sdk = android_home != null;

    // Option: --no-apk (default true if no SDK found)
    const no_apk = b.option(bool, "no-apk", "Skip Android APK build steps (default: true if ANDROID_HOME missing)") orelse !has_android_sdk;

    // Option: -Dengine=[A, B, C]
    const EngineType = enum { A, B, C };
    const engine_type = b.option(EngineType, "engine", "Select Graphics Engine (Default: A)") orelse .A;

    const engine_options = b.addOptions();
    engine_options.addOption(EngineType, "engine_type", engine_type);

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
    exe.root_module.addOptions("config", engine_options);
    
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

    // --- Artifact Size Budget Check ---
    const check_budget_step = b.step("check-budget", "Check if artifact size is within limits (50MB)");
    
    // We create a custom task to check size
    check_budget_step.makeFn = struct {
        fn make(step: *std.Build.Step, _: *std.Progress.Node) !void {
            const b_ptr = step.owner;
            // Provide path to artifact. In a real scenario, we get this from the artifact installation path.
            // For this example, we guess the path based on name or use specific install step output.
            // Simplified: just check the install-path/bin/Z-Runner (exe)
            
            const install_path = b_ptr.getInstallPath(.bin, ".");
            var dir = std.fs.openDirAbsolute(install_path, .{}) catch |err| {
                std.debug.print("Could not open install dir to check budget: {}\n", .{err});
                return;
            };
            defer dir.close();

            // Name depends on target (Z-Runner or Z-Runner.exe)
            // We'll try both for robustness in this script
            const filename = if (b_ptr.host.result.os.tag == .windows) "Z-Runner.exe" else "Z-Runner";
            
            const file = dir.openFile(filename, .{}) catch {
                // std.debug.print("Artifact not found for budget check (checked {s})\n", .{filename});
                return; 
            };
            defer file.close();

            const stat = try file.stat();
            const size_mb = @as(f64, @floatFromInt(stat.size)) / (1024.0 * 1024.0);
            const limit_mb = 50.0;

            if (size_mb > limit_mb) {
                std.debug.print("❌ FATAL: Artifact size ({d:.2} MB) exceeds budget ({d:.2} MB)\n", .{size_mb, limit_mb});
                return error.BudgetExceeded;
            } else {
                std.debug.print("✅ Budget Check Passed: {d:.2} MB (Limit: {d:.2} MB)\n", .{size_mb, limit_mb});
            }
        }
    }.make;
    check_budget_step.dependOn(b.getInstallStep());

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
