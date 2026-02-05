const std = @import("std");
const raylib = @import("raylib");

pub const Action = enum(u8) {
    None = 0,
    Jump,
    Slide,
    Dash,
    Interact,
    Pause,
};

pub const ActionSet = struct {
    actions: u64 = 0, // Bitmask of active actions

    pub fn set(self: *ActionSet, action: Action) void {
        self.actions |= (@as(u64, 1) << @intCast(@intFromEnum(action)));
    }

    pub fn isPressed(self: ActionSet, action: Action) bool {
        return (self.actions & (@as(u64, 1) << @intCast(@intFromEnum(action)))) != 0;
    }
};

/// Tracks input over time (for buffering/coyote time)
pub const InputState = struct {
    current: ActionSet,
    previous: ActionSet,
    
    // Simple buffer: Keep last N frames of actions? 
    // For now, just immediate state + pressed/released logic.
    
    pub fn init() InputState {
        return .{
            .current = .{},
            .previous = .{},
        };
    }

    pub fn update(self: *InputState) void {
        self.previous = self.current;
        self.current = .{};

        // TODO: Load rebindable mapping config
        // Default Key Mapping
        if (raylib.isKeyDown(.key_space) or raylib.isGamepadButtonDown(0, .gamepad_button_right_face_down)) {
            self.current.set(.Jump);
        }
        if (raylib.isKeyDown(.key_left_control) or raylib.isGamepadButtonDown(0, .gamepad_button_right_face_right)) {
            self.current.set(.Slide);
        }
        if (raylib.isKeyDown(.key_left_shift) or raylib.isGamepadButtonDown(0, .gamepad_button_right_trigger_2)) {
            self.current.set(.Dash);
        }
    }

    pub fn isJustPressed(self: InputState, action: Action) bool {
        return self.current.isPressed(action) and !self.previous.isPressed(action);
    }
};
