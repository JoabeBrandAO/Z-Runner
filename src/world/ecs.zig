const types = @import("../core/types.zig");
const player = @import("player.zig");
const physics = @import("physics.zig");

// Simple Sparse Set ECS or Archetype?
// Let's stick to a simple generational pool for Entities 
// and loose Arrays for Components for this executing phase.

const MAX_ENTITIES = 4096;

pub const Entity = types.Handle;

pub const Registry = struct {
    allocator: std.mem.Allocator,
    entity_pool: types.Pool(void, MAX_ENTITIES), // Items are void, we just need the IDs
    
    // Components
    // In a full engine, this would be a generic hashmap of TypeId -> ComponentStorage
    // For specific execution, we map explicitly:
    transforms: std.AutoHashMap(u16, Transform),
    velocities: std.AutoHashMap(u16, Velocity),
    controllers: std.AutoHashMap(u16, player.PlayerController),
    colliders: std.AutoHashMap(u16, physics.AABB),
    
    // Phase 4: Physics
    // colliders: ...

    pub fn init(allocator: std.mem.Allocator) Registry {
        return .{
            .allocator = allocator,
            .entity_pool = types.Pool(void, MAX_ENTITIES).init(),
            .transforms = std.AutoHashMap(u16, Transform).init(allocator),
            .velocities = std.AutoHashMap(u16, Velocity).init(allocator),
            .controllers = std.AutoHashMap(u16, player.PlayerController).init(allocator),
            .colliders = std.AutoHashMap(u16, physics.AABB).init(allocator),
        };
    }

    pub fn deinit(self: *Registry) void {
        self.transforms.deinit();
        self.velocities.deinit();
        self.controllers.deinit();
        self.colliders.deinit();
    }

    pub fn create(self: *Registry) !Entity {
        return self.entity_pool.add({});
    }
    
    pub fn destroy(self: *Registry, e: Entity) void {
        self.entity_pool.remove(e);
        // Clean up components
        _ = self.transforms.remove(e.index);
        _ = self.velocities.remove(e.index);
        _ = self.controllers.remove(e.index);
        _ = self.colliders.remove(e.index);
    }
    
    // --- Component Access ---
    
    pub fn add(self: *Registry, e: Entity, component: anytype) !void {
        const T = @TypeOf(component);
        if (T == Transform) {
            try self.transforms.put(e.index, component);
        } else if (T == Velocity) {
            try self.velocities.put(e.index, component);
        } else if (T == player.PlayerController) {
            try self.controllers.put(e.index, component);
        } else if (T == physics.AABB) {
            try self.colliders.put(e.index, component);
        } else {
            @compileError("Unknown component type");
        }
    }
    
    pub fn get(self: *Registry, comptime T: type, e: Entity) ?*T {
         if (T == Transform) {
            return self.transforms.getPtr(e.index);
        } else if (T == Velocity) {
            return self.velocities.getPtr(e.index);
        } else if (T == player.PlayerController) {
            return self.controllers.getPtr(e.index);
        } else if (T == physics.AABB) {
            return self.colliders.getPtr(e.index);
        }
        return null;
    }
};

// --- Components ---

pub const Transform = struct {
    position: [3]f32 = .{0, 0, 0},
    rotation: [3]f32 = .{0, 0, 0}, // Euler
    scale: [3]f32 = .{1, 1, 1},
};

pub const Velocity = struct {
    dx: f32 = 0,
    dy: f32 = 0,
    dz: f32 = 0,
};
