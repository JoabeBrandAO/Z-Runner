const std = @import("std");
const raylib = @import("raylib");

// --- Memory Management Strategy ---
// 1. General Purpose Allocator (GPA): Debug checked, used for long-lived systems.
// 2. Arena Allocator (Frame): Reset every frame. Zero fragmentation.
// 3. Fixed Buffer Allocator (Level): Pre-allocated block for level assets.

pub fn main() !void {
    // 1. Setup GPA
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    // 2. Setup Level Allocator (Simulation of a large pre-allocated block)
    // 50 MB for level data (adjust based on target platform logic later)
    const level_buffer = try allocator.alloc(u8, 50 * 1024 * 1024); 
    defer allocator.free(level_buffer);
    var level_fba = std.heap.FixedBufferAllocator.init(level_buffer);
    const level_allocator = level_fba.allocator();

    // 3. Setup Window
    raylib.setConfigFlags(raylib.ConfigFlags{ .window_resizable = true, .vsync_hint = true });
    raylib.initWindow(1280, 720, "Z-Runner - Zig Parkour Engine");
    defer raylib.closeWindow();
    raylib.setTargetFPS(60);

    // 4. Setup Frame Allocator (Arena)
    var frame_arena = std.heap.ArenaAllocator.init(allocator);
    defer frame_arena.deinit();

    // 5. Initialize Engine Systems
    var inputs = @import("core/input.zig").InputState.init();
    var assets = @import("core/assets.zig").AssetManager.init(allocator);
    defer assets.deinit();
    
    var world = @import("world/ecs.zig").Registry.init(allocator);
    defer world.deinit();
    
    // 6. Setup Renderer
    const rendering = @import("rendering/manager.zig");
    const render_types = @import("rendering/types.zig");
    var renderer = rendering.RenderManager.init();

    // 7. Initialize Abstraction Layer (Feature Flag Demo)
    const engine_monitor = @import("engines/monitor.zig");
    try engine_monitor.init();

    // Game State
    var frame_count: u64 = 0;
    
    // Physics State
    const DT: f32 = 1.0 / 60.0;
    var accumulator: f32 = 0.0;
    
    // Test Entity (Player)
    const player_entity = try world.create();
    try world.add(player_entity, @import("world/ecs.zig").Transform{ .position = .{0, 2, 0} });
    try world.add(player_entity, @import("world/player.zig").PlayerController{});

    // Main Game Loop
    while (!raylib.windowShouldClose()) {
        const frame_time = raylib.getFrameTime();
        
        // Reset Frame Allocator
        _ = frame_arena.reset(.retain_capacity);
        const frame_allocator = frame_arena.allocator();

        // --- INPUT ---
        inputs.update();
        
        // Mode Switch (Glitch Effect Trigger)
        if (raylib.isKeyPressed(.key_g)) {
            const next_mode: render_types.RenderMode = switch (renderer.mode) {
                .Retro2D => .Mobile3D,
                .Mobile3D => .HighFi3D,
                .HighFi3D => .Retro2D,
            };
            renderer.setMode(next_mode);
        }
        
        // --- LOGIC (Fixed Timestep) ---
        accumulator += frame_time;
        
        while (accumulator >= DT) {
             // Update Player
             if (world.get(@import("world/ecs.zig").Transform, player_entity)) |t| {
                 if (world.get(@import("world/player.zig").PlayerController, player_entity)) |pc| {
                     pc.update(t, inputs, DT);
                 }
             }
             
             accumulator -= DT;
        }
        
        // Camera Follow
        if (world.get(@import("world/ecs.zig").Transform, player_entity)) |t| {
             renderer.camera.target = .{ .x = t.position[0], .y = t.position[1], .z = t.position[2] };
             renderer.camera.position = .{ .x = t.position[0] + 10, .y = t.position[1] + 10, .z = t.position[2] + 10 };
        }

        // --- RENDER ---
        raylib.beginDrawing();
        defer raylib.endDrawing();
        
        switch (renderer.mode) {
            .Retro2D => raylib.clearBackground(raylib.Color.dark_purple),
            .Mobile3D => raylib.clearBackground(raylib.Color.ray_white),
            .HighFi3D => raylib.clearBackground(raylib.Color.black),
        }

        // Render World
        const ctx = render_types.RenderContext{
            .world = &world,
            .assets = &assets,
            .frame_allocator = frame_allocator,
            .screen_width = raylib.getScreenWidth(),
            .screen_height = raylib.getScreenHeight(),
            .view_camera = renderer.camera
        };
        renderer.render(ctx);
        
        // --- UI OVERLAY ---
        // Pass current player speed (placeholder 15.0) for visualization
        @import("core/ui.zig").drawHUD(renderer.mode, raylib.getScreenWidth(), raylib.getScreenHeight(), 15.0);
        
        // Debug Vis
        raylib.drawText("Press 'G' to Glitch/Switch Mode", 10, 10, 20, raylib.Color.red);

        if (world.get(@import("world/ecs.zig").Transform, player_entity)) |t| {
             const debug_pos = try std.fmt.allocPrintZ(frame_allocator, "Player Y: {d:.2}", .{t.position[1]});
             raylib.drawText(debug_pos, 10, 70, 20, raylib.Color.blue);
        }

        // Show Allocator Stats
        const debug_text = try std.fmt.allocPrintZ(frame_allocator, "Frame: {d}\nActions: {b}", .{
            frame_count,
            inputs.current.actions
        });
        raylib.drawText(debug_text, 10, 40, 20, raylib.Color.black);

        frame_count += 1;
    }
}
