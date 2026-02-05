const std = @import("std");
const raylib = @import("raylib");
const ecs = @import("../world/ecs.zig");
const assets = @import("../core/assets.zig");

pub const RenderMode = enum {
    Retro2D,
    Mobile3D,
    HighFi3D,
};

/// Context passed to every renderer's draw function
pub const RenderContext = struct {
    world: *ecs.Registry,
    assets: *assets.AssetManager,
    frame_allocator: std.mem.Allocator,
    screen_width: i32,
    screen_height: i32,
    view_camera: raylib.Camera3D, // Shared camera state (converted to 2D if needed)
};
