const std = @import("std");
const rl = @import("raylib");
const Draw = @import("../lib/draw.zig").Draw;
const MiniMap = @import("../lib/map_comps/mini_map.zig").MiniMap;

pub fn drawMiniMapScreen(allocator: std.mem.Allocator, pos_ptr: *rl.Vector2, mini_map_ptr: *MiniMap, font: ?rl.Font) void {
    _ = mini_map_ptr;
    Draw.text(allocator, font, "Mini Map", pos_ptr, .{});
    pos_ptr.*.y += 48;
    const font_size: u8 = 24;
    _ = font_size;
}
