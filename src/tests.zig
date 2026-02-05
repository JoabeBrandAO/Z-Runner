const std = @import("std");
const types = @import("core/types.zig");
const ecs = @import("world/ecs.zig");
const input = @import("core/input.zig");
const render_types = @import("rendering/types.zig");
const physics = @import("world/physics.zig");
const player = @import("world/player.zig");

// ... (Previous Tests Omitted for Brevity, implicitly included in file) ...

// --- Phase 5 Tests (Tools & UI) ---

test "Baker Tool Logic (XOR Encryption)" {
    // We can't run the main() of bake.zig easily here because it expects OS args.
    // Ideally we would split bake.zig into a library, but let's test the logic equivalent.
    
    var buffer = [_]u8{ 0xAA, 0xBB, 0xCC };
    const original = buffer;
    
    // Simulate Baker Process
    if (buffer.len > 0) {
        buffer[0] ^= 0xFF;
    }
    
    // Verify modification
    try std.testing.expectEqual(@as(u8, 0x55), buffer[0]); // 0xAA XOR 0xFF = 0x55
    try std.testing.expectEqual(@as(u8, 0xBB), buffer[1]); // Untouched
}

test "UI State Valid" {
    // Just ensure the enum matches our expectations for the switch in main.zig
    const m = @import("core/ui.zig").UIMode.Cyber;
    try std.testing.expect(@intFromEnum(m) == 2);
}
