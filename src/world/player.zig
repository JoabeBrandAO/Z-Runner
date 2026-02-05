const std = @import("std");
const ecs = @import("ecs.zig");
const input = @import("../core/input.zig");
const raylib = @import("raylib"); // For math helpers if needed, or std.math

pub const PlayerState = enum {
    Idle,
    Running,
    Jumping,
    Falling,
    WallRunningLeft,
    WallRunningRight,
    Sliding,
};

pub const PlayerController = struct {
    state: PlayerState = .Running,
    velocity: [3]f32 = .{0, 0, 0},
    speed: f32 = 10.0,
    jump_force: f32 = 12.0,
    
    // Coyote Time: Frames allowed to jump after leaving ground
    coyote_timer: u8 = 0, 
    const COYOTE_MAX = 10;

    pub fn update(self: *PlayerController, t: *ecs.Transform, inp: input.InputState, dt: f32) void {
        // 1. Friction / Drag
        self.velocity[0] *= 0.9;
        self.velocity[2] *= 0.9;

        // 2. State Machine
        switch (self.state) {
            .Running => {
                // Input Movement
                // Forward is implicit for "Runner" genre, but let's allow basic control
                self.velocity[2] = self.speed * dt; 
                
                if (inp.current.isPressed(.Jump) and self.coyote_timer > 0) {
                    self.performJump();
                }
                
                if (inp.current.isPressed(.Slide)) {
                    self.state = .Sliding;
                    // Lower hitbox logic would go here
                }
                
                // If not on ground (simulated), Fall
                if (t.position[1] > 0.01) {
                    // Logic for falling would check raycasts first
                    // For now, simple floor check
                }
            },
            .Jumping, .Falling => {
                // Gravity
                self.velocity[1] -= 25.0 * dt;
                self.velocity[2] = self.speed * dt; // Maintain momentum
                
                // Land Check (Simple floor at y=0)
                if (t.position[1] <= 0) {
                    t.position[1] = 0;
                    self.velocity[1] = 0;
                    self.state = .Running;
                    self.coyote_timer = COYOTE_MAX; // Reset coyote
                }
                
                // Check Wall Run (Left/Right Raycasts needed here)
            },
            .Sliding => {
                self.velocity[2] = self.speed * dt;
                // Friction or timer to go back to running
                if (inp.current.isPressed(.Jump)) {
                    // Jump Cancel slide
                    self.performJump();
                } else if (!inp.current.isPressed(.Slide)) {
                    self.state = .Running;
                }
            },
            .WallRunningLeft, .WallRunningRight => {
                self.velocity[1] = 0; // Defy gravity
                // Logic to drop off if disconnected from wall
            },
            else => {},
        }
        
        // 3. Apply Velocity
        t.position[0] += self.velocity[0];
        t.position[1] += self.velocity[1];
        t.position[2] += self.velocity[2];
        
        // 4. Tick Timers
        if (self.coyote_timer > 0 and self.state != .Running) {
            self.coyote_timer -= 1;
        }
    }
    
    fn performJump(self: *PlayerController) void {
         self.velocity[1] = self.jump_force * 0.016; // Impulse
         self.state = .Jumping;
         self.coyote_timer = 0;
    }
};
