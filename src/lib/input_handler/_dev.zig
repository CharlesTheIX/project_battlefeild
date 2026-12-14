const std = @import("std");
const rl = @import("raylib");
const InputHandler = @import("root.zig").InputHandler;
const drawText = @import("../draw/root.zig").drawText;

const DrawInputHandlerDetailsOpts = struct { font: ?rl.Font = null, font_size: u8 = 16, color: rl.Color = rl.Color.black };
pub fn drawInputHandlerDetails(input_handler_ptr: *InputHandler, pos_ptr: *rl.Vector2, allocator: std.mem.Allocator, opts: DrawInputHandlerDetailsOpts) void {
    _ = input_handler_ptr; // Suppress unused variable warning for now
    const font = opts.font;
    const color = opts.color;
    const font_size = opts.font_size;
    const font_size_f32 = @as(f32, @floatFromInt(opts.font_size));
    drawText(allocator, font, "Input Handler Details", pos_ptr, .{ .font_size = font_size * 2, .color = color });
    pos_ptr.*.y += font_size_f32 * 2;
}
