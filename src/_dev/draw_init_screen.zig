const std = @import("std");
const rl = @import("raylib");
const Draw = @import("../lib/draw.zig").Draw;

pub fn drawInitScreen(allocator: std.mem.Allocator, pos_ptr: *rl.Vector2, font: ?rl.Font) void {
    Draw.text(allocator, font, "Developer Screen", pos_ptr, .{});
    pos_ptr.*.y += 48;
    const font_size: u8 = 24;
    const fps_slice = std.fmt.allocPrint(allocator, "-- FPS: {}", .{rl.getFPS()}) catch "FPS: unknown";
    defer allocator.free(fps_slice);
    Draw.text(allocator, font, fps_slice, pos_ptr, .{ .font_size = font_size });
}
