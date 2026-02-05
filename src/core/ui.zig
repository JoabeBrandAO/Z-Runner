const std = @import("std");
const raylib = @import("raylib");
const render_types = @import("../rendering/types.zig");

pub const UIMode = enum {
    Pixel,
    Clean,
    Cyber,
};

pub fn drawHUD(mode: render_types.RenderMode, screen_width: i32, screen_height: i32, speed: f32) void {
    _ = screen_height;
    
    switch (mode) {
        .Retro2D => {
            // Pixel Art Style HUD
            raylib.drawText("SCORE: 000100", 20, 20, 20, raylib.Color.lime);
            raylib.drawText("SPD: >>", 20, 50, 20, raylib.Color.lime);
            
            // Scanlines
            raylib.drawRectangle(0, 0, screen_width, 4, raylib.Color.init(0, 255, 0, 50));
        },
        .Mobile3D => {
            // Clean / Mobile UI
            // Simple bar at bottom
            raylib.drawRectangle(20, 20, 200, 30, raylib.Color.light_gray);
            raylib.drawRectangle(20, 20, @as(i32, @intFromFloat(speed * 10)), 30, raylib.Color.sky_blue);
            raylib.drawText("SPEED", 30, 25, 20, raylib.Color.dark_gray);
        },
        .HighFi3D => {
            // Cyberpunk holographic style
            const speed_int = @as(i32, @intFromFloat(speed * 10.0));
            raylib.drawText(raylib.textFormat("%03d KM/H", speed_int), screen_width - 200, 50, 40, raylib.Color.gold);
            
            // Glitchy elements (simulated)
            raylib.drawRectangleLines(screen_width - 210, 40, 200, 60, raylib.Color.gold);
        },
    }
}
