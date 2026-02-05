// src/engines/monitor.zig
const std = @import("std");
const config = @import("config"); // Options from build.zig

pub const EngineType = enum { A, B, C };
pub const active_engine: EngineType = config.engine_type;

pub fn init() !void {
    switch (active_engine) {
        .A => std.debug.print("Initializing Engine A (Low Level)\n", .{}),
        .B => std.debug.print("Initializing Engine B (Mid Level)\n", .{}),
        .C => std.debug.print("Initializing Engine C (Experimental)\n", .{}),
    }
}
