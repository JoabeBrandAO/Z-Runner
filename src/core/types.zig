const std = @import("std");

/// A safe handle to a resource or entity.
/// Uses a generation counter to detect use-after-free or stale references.
pub const Handle = packed struct {
    index: u16,
    generation: u16,

    pub fn format(
        self: Handle,
        comptime fmt: []const u8,
        options: std.fmt.FormatOptions,
        writer: anytype,
    ) !void {
        _ = fmt;
        _ = options;
        try writer.print("Handle({d}:{d})", .{ self.index, self.generation });
    }
};

/// Generic pool to manage objects with Generational Handles.
pub fn Pool(comptime T: type, comptime MAX_SIZE: u32) type {
    return struct {
        entries: [MAX_SIZE]Entry = undefined,
        free_indices: [MAX_SIZE]u16 = undefined,
        free_count: u32 = 0,

        const Entry = struct {
            item: T,
            generation: u16,
            live: bool,
        };

        const Self = @This();

        pub fn init() Self {
            var self = Self{};
            var i: u32 = 0;
            while (i < MAX_SIZE) : (i += 1) {
                // Initialize free list in reverse so we pop 0 first
                self.free_indices[i] = @intCast(MAX_SIZE - 1 - i);
                self.entries[i] = .{ .item = undefined, .generation = 0, .live = false };
            }
            self.free_count = MAX_SIZE;
            return self;
        }

        pub fn add(self: *Self, item: T) !Handle {
            if (self.free_count == 0) return error.PoolFull;

            self.free_count -= 1;
            const index = self.free_indices[self.free_count];
            var entry = &self.entries[index];

            entry.item = item;
            entry.live = true;
            // Generation stays same (0) for first use, increments on free logic if we wanted strictly unique
            // But typically we increment generation ON FREE or ON ALLOC. Let's increment on alloc to be safe?
            // Actually standard pattern: increment on free. But here we can just say current gen.
            
            return Handle{ .index = index, .generation = entry.generation };
        }

        pub fn get(self: *Self, handle: Handle) ?*T {
            if (handle.index >= MAX_SIZE) return null;
            var entry = &self.entries[handle.index];
            
            if (!entry.live) return null;
            if (entry.generation != handle.generation) return null;
            
            return &entry.item;
        }
        
        pub fn remove(self: *Self, handle: Handle) void {
            if (handle.index >= MAX_SIZE) return;
            var entry = &self.entries[handle.index];

            if (entry.live and entry.generation == handle.generation) {
                entry.live = false;
                entry.generation += 1; // Invalidate old handles
                
                self.free_indices[self.free_count] = handle.index;
                self.free_count += 1;
            }
        }
    };
}
