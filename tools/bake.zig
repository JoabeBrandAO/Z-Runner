const std = @import("std");

/// Simple Asset Baker
/// Usage: bake.exe <input_file> <output_file>
/// Simulates processing a PNG/OBJ into a raw binary blob for faster loading.
pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const args = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, args);

    if (args.len < 3) {
        std.debug.print("Usage: bake <input> <output>\n", .{});
        return;
    }

    const input_path = args[1];
    const output_path = args[2];

    std.debug.print("Baking {s} -> {s}...\n", .{input_path, output_path});

    // 1. Open Input
    const cwd = std.fs.cwd();
    const in_file = try cwd.openFile(input_path, .{});
    defer in_file.close();

    const file_size = try in_file.getEndPos();
    const buffer = try allocator.alloc(u8, file_size);
    defer allocator.free(buffer);

    _ = try in_file.readAll(buffer);

    // 2. "Process" (Simulate compression or format conversion)
    // For this demo, we just XOR the first byte to show we touched it.
    if (buffer.len > 0) {
        buffer[0] ^= 0xFF; // Simple "Obfuscation"
    }

    // 3. Write Output
    const out_file = try cwd.createFile(output_path, .{});
    defer out_file.close();

    try out_file.writeAll(buffer);

    std.debug.print("Success! Baked {d} bytes.\n", .{file_size});
}
