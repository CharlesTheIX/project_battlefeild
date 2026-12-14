const std = @import("std");
const rl = @import("raylib");
const MiniMap = @import("../lib/map/root.zig").MiniMap;
const drawText = @import("../lib/draw/root.zig").drawText;

pub fn drawMiniMapScreen(allocator: std.mem.Allocator, pos_ptr: *rl.Vector2, mini_map_ptr: *MiniMap, font: ?rl.Font) void {
    _ = mini_map_ptr;
    drawText(allocator, font, "Mini Map", pos_ptr, .{});
    pos_ptr.*.y += 48;
    const font_size: u8 = 24;
    _ = font_size;
}
