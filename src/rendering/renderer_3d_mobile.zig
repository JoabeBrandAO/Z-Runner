const std = @import("std");
const raylib = @import("raylib");
const types = @import("types.zig");
const ecs = @import("../world/ecs.zig");

pub fn draw(ctx: types.RenderContext) void {
    // Standard 3D Mode
    raylib.beginMode3D(ctx.view_camera);
    defer raylib.endMode3D();

    raylib.drawGrid(20, 1.0);

    // Iterate Entities
    var it = ctx.world.transforms.iterator();
    while (it.next()) |entry| {
        const t = entry.value_ptr;
        
        const pos = raylib.Vector3{ 
            .x = t.position[0], 
            .y = t.position[1], 
            .z = t.position[2] 
        };
        
        // Simple Cube Rendering for Mobile (Low Poly)
        raylib.drawCube(pos, 1.0, 1.0, 1.0, raylib.Color.blue);
        raylib.drawCubeWires(pos, 1.0, 1.0, 1.0, raylib.Color.dark_blue);
    }
}
