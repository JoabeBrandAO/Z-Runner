const std = @import("std");
const raylib = @import("raylib");
const types = @import("types.zig");
const ecs = @import("../world/ecs.zig");

// In the future, this file will import 'rlgl' and issue raw GL commands
// for shadow mapping and HDR buffers.

pub fn draw(ctx: types.RenderContext) void {
    // High-Fi Mode
    // 1. We would bind a Framebuffer here for post-processing.
    
    raylib.beginMode3D(ctx.view_camera);
    defer raylib.endMode3D();

    raylib.drawGrid(20, 1.0);
    
    // Simulate "High Quality" ground with a plane + reflection (conceptual)
    raylib.drawPlane(.{ .x = 0, .y = 0, .z = 0 }, .{ .x = 50, .y = 50 }, raylib.Color.light_gray);

    // Iterate Entities
    var it = ctx.world.transforms.iterator();
    while (it.next()) |entry| {
        const t = entry.value_ptr;
        
        const pos = raylib.Vector3{ 
            .x = t.position[0], 
            .y = t.position[1], 
            .z = t.position[2] 
        };
        
        // High-Fi rendering:
        // Use a Sphere + Light simulation (Gradient) instead of a flat Cube
        raylib.drawSphere(pos, 0.5, raylib.Color.gold);
        
        // Add a "Bloom" glow (fake) by drawing larger transparent spheres
        raylib.drawSphere(pos, 0.6, raylib.Color.init(255, 215, 0, 100));
        raylib.drawSphere(pos, 0.8, raylib.Color.init(255, 215, 0, 50));
    }
}
