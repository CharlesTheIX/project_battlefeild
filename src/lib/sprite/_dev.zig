const std = @import("std");
const rl = @import("raylib");
const Draw = @import("../draw.zig").Draw;
const Sprite = @import("root.zig").Sprite;

const DrawSpriteDetailsOpts = struct { font: ?rl.Font = null, font_size: u8 = 16, color: rl.Color = rl.Color.black };
pub fn drawSpriteDetails(sprite_ptr: *Sprite, pos_ptr: *rl.Vector2, allocator: std.mem.Allocator, opts: DrawSpriteDetailsOpts) void {
    const font = opts.font;
    const color = opts.color;
    const font_size = opts.font_size;
    const font_size_f32 = @as(f32, @floatFromInt(opts.font_size));
    Draw.text(allocator, font, "Sprite Details", pos_ptr, .{ .font_size = font_size * 2, .color = color });
    pos_ptr.*.y += font_size_f32;

    var label = std.fmt.allocPrint(allocator, "-- State: {s}", .{sprite_ptr.*.state.toSlice()}) catch "-- State: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Direction: {s}", .{sprite_ptr.*.direction.toSlice()}) catch "-- Direction: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Frame: {d}", .{sprite_ptr.*.current_frame}) catch "-- Frame: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Position: ({d}, {d})", .{ sprite_ptr.*.pos.x, sprite_ptr.*.pos.y }) catch "-- Position: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
}
