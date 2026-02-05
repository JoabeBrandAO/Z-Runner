const std = @import("std");
const raylib = @import("raylib");
const types = @import("types.zig");

// Max textures we expect to enforce strict memory limits. 
// Can be bumped, but good to have a ceiling.
const MAX_TEXTURES = 1024;

pub const AssetManager = struct {
    texture_pool: types.Pool(raylib.Texture2D, MAX_TEXTURES),
    allocator: std.mem.Allocator,

    pub fn init(allocator: std.mem.Allocator) AssetManager {
        return .{
            .texture_pool = types.Pool(raylib.Texture2D, MAX_TEXTURES).init(),
            .allocator = allocator,
        };
    }

    pub fn deinit(self: *AssetManager) void {
        // Unload all textures
        // iterate via pool? The Pool struct implementation I generated 
        // didn't expose an iterator, so in a real app we'd add that.
        // For now, let's just assume we clear everything on shutdown.
        // Or we iterate raw array.
        for (self.texture_pool.entries) |entry| {
            if (entry.live) {
                raylib.unloadTexture(entry.item);
            }
        }
    }

    /// Loads a texture from disk and returns a Handle.
    /// Deduplication logic would go here (hash map of file paths).
    pub fn loadTexture(self: *AssetManager, path: [:0]const u8) !types.Handle {
        // Here we could implement the "Baked" loader later.
        // For now, standard Raylib load.
        const tex = raylib.loadTexture(path);
        if (tex.id == 0) {
            std.debug.print("Failed to load texture: {s}\n", .{path});
            return error.AssetLoadFailed;
        }
        
        return self.texture_pool.add(tex);
    }
    
    pub fn getTexture(self: *AssetManager, handle: types.Handle) ?*raylib.Texture2D {
        return self.texture_pool.get(handle);
    }
};
