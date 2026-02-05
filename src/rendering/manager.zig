const std = @import("std");
const raylib = @import("raylib");
const types = @import("types.zig");

// Import the three implementations
const r2d = @import("renderer_2d.zig");
const r3d_mob = @import("renderer_3d_mobile.zig");
const r3d_high = @import("renderer_3d_high.zig");

pub const RenderManager = struct {
    mode: types.RenderMode,
    camera: raylib.Camera3D,

    pub fn init() RenderManager {
        return .{
            .mode = .Mobile3D, // Default
            .camera = raylib.Camera3D{
                .position = .{ .x = 10.0, .y = 10.0, .z = 10.0 },
                .target = .{ .x = 0.0, .y = 0.0, .z = 0.0 },
                .up = .{ .x = 0.0, .y = 1.0, .z = 0.0 },
                .fovy = 45.0,
                .projection = .camera_perspective,
            },
        };
    }

    pub fn setMode(self: *RenderManager, mode: types.RenderMode) void {
        self.mode = mode;
        // Logic to adjust camera when switching modes could go here
        // e.g. snap to side view for 2D, although renderer_2d handles that virtually.
    }

    pub fn render(self: *RenderManager, ctx: types.RenderContext) void {
        // Here is the runtime switch
        switch (self.mode) {
            .Retro2D => r2d.draw(ctx),
            .Mobile3D => r3d_mob.draw(ctx),
            .HighFi3D => r3d_high.draw(ctx),
        }
    }
};
