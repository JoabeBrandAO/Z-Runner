const std = @import("std");
const ecs = @import("ecs.zig");

pub const AABB = struct {
    min: [3]f32,
    max: [3]f32,

    pub fn fromCenterSize(center: [3]f32, size: [3]f32) AABB {
        return .{
            .min = .{ center[0] - size[0]/2, center[1] - size[1]/2, center[2] - size[2]/2 },
            .max = .{ center[0] + size[0]/2, center[1] + size[1]/2, center[2] + size[2]/2 },
        };
    }

    pub fn intersects(self: AABB, other: AABB) bool {
        return (self.min[0] <= other.max[0] and self.max[0] >= other.min[0]) and
               (self.min[1] <= other.max[1] and self.max[1] >= other.min[1]) and
               (self.min[2] <= other.max[2] and self.max[2] >= other.min[2]);
    }
};

pub const Ray = struct {
    origin: [3]f32,
    direction: [3]f32, // Normalized
};

pub const RayHit = struct {
    distance: f32,
    point: [3]f32,
    normal: [3]f32,
    entity: ecs.Entity,
};

/// Spatial Hash Grid for Broad Phase Collision
/// Maps world position buckets to a list of Entity handles.
pub const SpatialGrid = struct {
    cell_size: f32,
    cells: std.AutoHashMap(u64, std.ArrayList(ecs.Entity)),
    allocator: std.mem.Allocator,

    pub fn init(allocator: std.mem.Allocator, cell_size: f32) SpatialGrid {
        return .{
            .cell_size = cell_size,
            .cells = std.AutoHashMap(u64, std.ArrayList(ecs.Entity)).init(allocator),
            .allocator = allocator,
        };
    }

    pub fn deinit(self: *SpatialGrid) void {
        var it = self.cells.valueIterator();
        while (it.next()) |list| {
            list.deinit();
        }
        self.cells.deinit();
    }

    fn hash(self: SpatialGrid, x: f32, z: f32) u64 {
        const ix = @as(i32, @intFromFloat(std.math.floor(x / self.cell_size)));
        const iz = @as(i32, @intFromFloat(std.math.floor(z / self.cell_size)));
        // Simple hash: (x * 73856093) ^ (z * 19349663)
        // Or packed u64 if range allows. Let's use packed for determinism.
        return @as(u64, @bitCast(@as(i64, ix))) ^ (@as(u64, @bitCast(@as(i64, iz))) << 32);
    }

    /// Clears grid and re-inserts all static colliders (call once per level load or frame for dynamic)
    pub fn rebuild(self: *SpatialGrid, registry: *ecs.Registry) !void {
        // Clear
        var it = self.cells.valueIterator();
        while (it.next()) |list| {
            list.clearRetainingCapacity();
        }

        // Insert
        // In a real iteration we would query registry for Colliders
        // For now, placeholder loop
        _ = registry; 
    }
    
    pub fn insert(self: *SpatialGrid, pos: [3]f32, entity: ecs.Entity) !void {
        const h = self.hash(pos[0], pos[2]);
        const res = try self.cells.getOrPut(h);
        if (!res.found_existing) {
            res.value_ptr.* = std.ArrayList(ecs.Entity).init(self.allocator);
        }
        try res.value_ptr.append(entity);
    }

    pub fn queryNearby(self: *SpatialGrid, pos: [3]f32) ?[]const ecs.Entity {
        const h = self.hash(pos[0], pos[2]);
        if (self.cells.get(h)) |list| {
            return list.items;
        }
        return null;
    }
};
