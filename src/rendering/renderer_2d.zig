const std = @import("std");
const raylib = @import("raylib");
const types = @import("types.zig");
const ecs = @import("../world/ecs.zig");

pub fn draw(ctx: types.RenderContext) void {
    // 1. Setup 2D Camera (Derived from the 3D position)
    // We ignore the Camera3D's full perspective and just take the Target vs Position for panning.
    
    // In Retro mode, we assume side-scrolling. 
    // Player Z becomes "Depth" (Sorting), Player X is "Horizontal", Player Y is "Vertical".
    
    // For this prototype, we'll just draw a "Fake 2D" view.
    
    const camera_2d = raylib.Camera2D{
        .offset = .{ .x = @as(f32, @floatFromInt(ctx.screen_width)) / 2.0, .y = @as(f32, @floatFromInt(ctx.screen_height)) / 2.0 },
        .target = .{ .x = ctx.view_camera.target.x * 50.0, .y = -ctx.view_camera.target.y * 50.0 }, // Scale world to pixels
        .rotation = 0.0,
        .zoom = 1.0,
    };

    raylib.beginMode2D(camera_2d);
    defer raylib.endMode2D();

    // Fake Background (Parallax placeholder)
    raylib.drawRectangle(-1000, -1000, 2000, 2000, raylib.Color.dark_purple);
    
    // Grid for reference
    var i: i32 = -10;
    while (i < 10) : (i += 1) {
        raylib.drawLine(i * 100, -500, i * 100, 500, raylib.Color.purple);
    }

    // Iterate Entities
    // In a real ECS we'd query: world.view(.{Transform, Sprite})
    // Here we iterate all transforms manually for the demo
    var it = ctx.world.transforms.iterator();
    while (it.next()) |entry| {
        const t = entry.value_ptr;
        // Project 3D pos to 2D
        const px = t.position[0] * 50.0;
        const py = -t.position[1] * 50.0; // Invert Y for 2D screen coords
        
        // Shadow
        raylib.drawEllipse(@intFromFloat(px), @intFromFloat(py + 25.0), 20, 10, raylib.Color.black);
        
        // Character (Sprite Placeholder)
        // 2D Mode renders as a Rectangle/Sprite
        raylib.drawRectangle(
            @intFromFloat(px - 25.0), 
            @intFromFloat(py - 25.0), 
            50, 
            50, 
            raylib.Color.lime
        );
    }
}
