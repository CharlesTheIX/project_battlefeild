const std = @import("std");
const rl = @import("raylib");
const Draw = @import("../lib/draw.zig").Draw;
const MouseClick = @import("../lib/input_comps/mouse_click.zig").MouseClick;
const KeyboardKey = @import("../lib/input_comps/keyboard_key.zig").KeyboardKey;
const InputHandler = @import("../lib/input_comps/input_handler.zig").InputHandler;
const getTextWidth = @import("../lib/utils.zig").getTextWidth;
const sliceToSentinel = @import("../lib/utils.zig").sliceToSentinel;

pub fn drawInputHandlerScreen(allocator: std.mem.Allocator, pos_ptr: *rl.Vector2, input_handler_ptr: *InputHandler, font: ?rl.Font, init_pos_x: u8) void {
    Draw.text(allocator, font, "Input Handler", pos_ptr, .{});
    pos_ptr.*.y += 48;
    const font_size: u8 = 24;
    const mouse = input_handler_ptr.*.mouse;
    var kb = input_handler_ptr.*.keyboard;
    const space_width = getTextWidth(allocator, font, " ", font_size);

    var active_key_count: usize = 0;
    var label: []const u8 = "-- Keyboard Active Keys:";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size });
    pos_ptr.x += getTextWidth(allocator, font, label, font_size) + space_width;
    for (KeyboardKey.arr()) |key| {
        if (kb.active_keys.get(key) != null) {
            const key_name = key.toSlice(.{});
            const key_name_sentinel = sliceToSentinel(allocator, key_name);
            Draw.text(allocator, font, key_name_sentinel, pos_ptr, .{ .font_size = font_size });
            active_key_count += 1;
            allocator.free(key_name_sentinel);
            pos_ptr.x += getTextWidth(allocator, font, key_name, font_size) + space_width;
        }
    }
    if (active_key_count == 0) Draw.text(allocator, font, "None", pos_ptr, .{ .font_size = font_size });
    pos_ptr.y += 32;
    pos_ptr.x = @as(f32, @floatFromInt(init_pos_x));

    label = "-- Keyboard Most Recent Key:";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size });
    pos_ptr.x += getTextWidth(allocator, font, label, font_size) + space_width;
    const most_recent_key = kb.mostRecentlyPressedKey();
    if (most_recent_key) |key| {
        const key_name = key.toSlice(.{});
        const key_name_sentinel = sliceToSentinel(allocator, key_name);
        Draw.text(allocator, font, key_name_sentinel, pos_ptr, .{ .font_size = font_size });
        allocator.free(key_name_sentinel);
        pos_ptr.x += getTextWidth(allocator, font, key_name, font_size) + space_width;
    } else Draw.text(allocator, font, "None", pos_ptr, .{ .font_size = font_size });
    pos_ptr.y += 32;
    pos_ptr.x = @as(f32, @floatFromInt(init_pos_x));

    label = "-- Mouse Active Buttons:";
    var active_button_count: usize = 0;
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size });
    pos_ptr.x += getTextWidth(allocator, font, label, font_size) + space_width;
    for (MouseClick.arr()) |button| {
        if (mouse.active_clicks.get(button) != null) {
            const click_name = button.toSlice(.{});
            const click_name_sentinel = sliceToSentinel(allocator, click_name);
            Draw.text(allocator, font, click_name_sentinel, pos_ptr, .{ .font_size = font_size });
            active_button_count += 1;
            allocator.free(click_name_sentinel);
            pos_ptr.x += getTextWidth(allocator, font, click_name, font_size) + space_width;
        }
    }
    if (active_button_count == 0) Draw.text(allocator, font, "None", pos_ptr, .{ .font_size = font_size });
    pos_ptr.y += 32;
    pos_ptr.x = @as(f32, @floatFromInt(init_pos_x));

    label = "-- Mouse Cursor:";
    const mouse_cursor_text = std.fmt.allocPrint(allocator, "{s} {s}", .{ label, mouse.cursor.toSlice(.{}) }) catch "unknown";
    const mouse_cursor_sentinel = sliceToSentinel(allocator, mouse_cursor_text);
    Draw.text(allocator, font, mouse_cursor_sentinel, pos_ptr, .{ .font_size = font_size });
    allocator.free(mouse_cursor_text);
    allocator.free(mouse_cursor_sentinel);
    pos_ptr.y += 32;
    pos_ptr.x = @as(f32, @floatFromInt(init_pos_x));

    label = "-- Mouse Position:";
    const mouse_pos_text = std.fmt.allocPrint(allocator, "{s} {d}, {d}", .{ label, mouse.pos.x, mouse.pos.y }) catch "unknown";
    const mouse_pos_sentinel = sliceToSentinel(allocator, mouse_pos_text);
    Draw.text(allocator, font, mouse_pos_sentinel, pos_ptr, .{ .font_size = font_size });
    allocator.free(mouse_pos_text);
    allocator.free(mouse_pos_sentinel);
    pos_ptr.y += 32;
    pos_ptr.x = @as(f32, @floatFromInt(init_pos_x));

    label = "-- Mouse Scroll:";
    const mouse_scroll_text = std.fmt.allocPrint(allocator, "{s} {d}, {d}", .{ label, mouse.scroll.x, mouse.scroll.y }) catch "unknown";
    const mouse_scroll_sentinel = sliceToSentinel(allocator, mouse_scroll_text);
    Draw.text(allocator, font, mouse_scroll_sentinel, pos_ptr, .{ .font_size = font_size });
    allocator.free(mouse_scroll_text);
    allocator.free(mouse_scroll_sentinel);
}
