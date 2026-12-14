const std = @import("std");
const rl = @import("raylib");
const sliceToSentinel = @import("../../utils.zig").sliceToSentinel;

const DrawTextOpts = struct { font_size: u8 = 32, color: rl.Color = .white, origin: rl.Vector2 = .zero(), rotation: f32 = 0.0, spacing: f32 = 1.0 };
pub fn drawText(allocator: std.mem.Allocator, font: ?rl.Font, content: []const u8, pos_ptr: *rl.Vector2, opts: DrawTextOpts) void {
    const tint = opts.color;
    const content_sentinel = sliceToSentinel(allocator, content);
    defer allocator.free(content_sentinel);
    if (font) |f| {
        const origin = opts.origin;
        const spacing = opts.spacing;
        const rotation = opts.rotation;
        const font_size = @as(f32, @floatFromInt(opts.font_size));
        rl.drawTextPro(f, content_sentinel, pos_ptr.*, origin, rotation, font_size, spacing, tint);
    } else {
        const pos_x = @as(i32, @intFromFloat(pos_ptr.*.x));
        const pos_y = @as(i32, @intFromFloat(pos_ptr.*.y));
        const font_size = @as(i32, @intCast(opts.font_size));
        rl.drawText(content_sentinel, pos_x, pos_y, font_size, tint);
    }
}
