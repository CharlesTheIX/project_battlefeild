const std = @import("std");
const rl = @import("raylib");
const App = @import("../root.zig").App;
const Map = @import("../lib/map.zig").Map;
const Draw = @import("../lib/draw.zig").Draw;
const Timer = @import("../lib/timer.zig").Timer;
const Camera = @import("../lib/camera.zig").Camera;
const MouseClick = @import("../lib/mouse.zig").MouseClick;
const KeyboardKey = @import("../lib/keyboard.zig").KeyboardKey;
const InputHandler = @import("../lib/input_handler.zig").InputHandler;
const getTextWidth = @import("../lib/utils.zig").getTextWidth;
const sliceToSentinel = @import("../lib/utils.zig").sliceToSentinel;

const init_pos_x: u8 = 32;
const init_pos_y: u8 = 32;

pub const Dev = struct {
    active_screen: ?u8 = null,
    keyboard_input_timer: Timer = Timer.init(1.0),

    pub fn deinit(self: *Dev) void {
        _ = self;
    }

    pub fn draw(self: *Dev, app_ptr: *App) void {
        if (self.active_screen) |screen| {
            const background_rec = rl.Rectangle.init(0, 0, @as(f32, @floatFromInt(rl.getScreenWidth())), @as(f32, @floatFromInt(rl.getScreenHeight())));
            const background_color = rl.Color.black.alpha(0.8);
            rl.drawRectangleRec(background_rec, background_color);
            var pos = rl.Vector2.init(@as(f32, @floatFromInt(init_pos_x)), @as(f32, @floatFromInt(init_pos_y)));
            const font = app_ptr.*.font;
            const allocator = app_ptr.*.ctx_ptr.*.allocator;
            switch (screen) {
                0 => drawInitScreen(allocator, &pos, font),
                1 => drawInputHandlerScreen(allocator, &pos, app_ptr.*.input_handler, font),
                2 => drawCameraScreen(allocator, pos, app_ptr.*.camera, font),
                3 => drawMapScreen(allocator, pos, app_ptr.*.map, font),
                else => {},
            }
        } else return;
    }

    fn drawCameraScreen(allocator: std.mem.Allocator, pos: rl.Vector2, camera: Camera, font: ?rl.Font) void {
        _ = allocator;
        _ = font;
        _ = pos;
        _ = camera;
    }

    fn drawInitScreen(allocator: std.mem.Allocator, pos: *rl.Vector2, font: ?rl.Font) void {
        Draw.text(allocator, font, "Developer Screen", pos.*, .{});
        pos.y += 48;
        const font_size: u8 = 24;
        const fps_slice = std.fmt.allocPrint(allocator, "-- FPS: {}", .{rl.getFPS()}) catch "FPS: unknown";
        defer allocator.free(fps_slice);
        Draw.text(allocator, font, fps_slice, pos.*, .{ .font_size = font_size });
    }

    fn drawInputHandlerScreen(allocator: std.mem.Allocator, pos: *rl.Vector2, input_handler: InputHandler, font: ?rl.Font) void {
        Draw.text(allocator, font, "Input Handler", pos.*, .{});
        pos.y += 48;
        const font_size: u8 = 24;
        const mouse = input_handler.mouse;
        var kb = input_handler.keyboard;
        const space_width = getTextWidth(allocator, font, " ", font_size);

        var active_key_count: usize = 0;
        var label: []const u8 = "-- Keyboard Active Keys:";
        Draw.text(allocator, font, label, pos.*, .{ .font_size = font_size });
        pos.x += getTextWidth(allocator, font, label, font_size) + space_width;
        for (KeyboardKey.arr()) |key| {
            if (kb.active_keys.get(key) != null) {
                const key_name = key.toSlice(.{});
                const key_name_sentinel = sliceToSentinel(allocator, key_name);
                Draw.text(allocator, font, key_name_sentinel, pos.*, .{ .font_size = font_size });
                active_key_count += 1;
                allocator.free(key_name_sentinel);
                pos.x += getTextWidth(allocator, font, key_name, font_size) + space_width;
            }
        }
        if (active_key_count == 0) Draw.text(allocator, font, "None", pos.*, .{ .font_size = font_size });
        pos.y += 32;
        pos.x = @as(f32, @floatFromInt(init_pos_x));

        label = "-- Keyboard Most Recent Key:";
        Draw.text(allocator, font, label, pos.*, .{ .font_size = font_size });
        pos.x += getTextWidth(allocator, font, label, font_size) + space_width;
        const most_recent_key = kb.mostRecentlyPressedKey();
        if (most_recent_key) |key| {
            const key_name = key.toSlice(.{});
            const key_name_sentinel = sliceToSentinel(allocator, key_name);
            Draw.text(allocator, font, key_name_sentinel, pos.*, .{ .font_size = font_size });
            allocator.free(key_name_sentinel);
            pos.x += getTextWidth(allocator, font, key_name, font_size) + space_width;
        } else Draw.text(allocator, font, "None", pos.*, .{ .font_size = font_size });
        pos.y += 32;
        pos.x = @as(f32, @floatFromInt(init_pos_x));

        label = "-- Mouse Active Buttons:";
        var active_button_count: usize = 0;
        Draw.text(allocator, font, label, pos.*, .{ .font_size = font_size });
        pos.x += getTextWidth(allocator, font, label, font_size) + space_width;
        for (MouseClick.arr()) |button| {
            if (mouse.active_clicks.get(button) != null) {
                const click_name = button.toSlice(.{});
                const click_name_sentinel = sliceToSentinel(allocator, click_name);
                Draw.text(allocator, font, click_name_sentinel, pos.*, .{ .font_size = font_size });
                active_button_count += 1;
                allocator.free(click_name_sentinel);
                pos.x += getTextWidth(allocator, font, click_name, font_size) + space_width;
            }
        }
        if (active_button_count == 0) Draw.text(allocator, font, "None", pos.*, .{ .font_size = font_size });
        pos.y += 32;
        pos.x = @as(f32, @floatFromInt(init_pos_x));

        label = "-- Mouse Cursor:";
        const mouse_cursor_text = std.fmt.allocPrint(allocator, "{s} {s}", .{ label, mouse.cursor.toSlice(.{}) }) catch "unknown";
        const mouse_cursor_sentinel = sliceToSentinel(allocator, mouse_cursor_text);
        Draw.text(allocator, font, mouse_cursor_sentinel, pos.*, .{ .font_size = font_size });
        allocator.free(mouse_cursor_text);
        allocator.free(mouse_cursor_sentinel);
        pos.y += 32;
        pos.x = @as(f32, @floatFromInt(init_pos_x));

        label = "-- Mouse Position:";
        const mouse_pos_text = std.fmt.allocPrint(allocator, "{s} {d}, {d}", .{ label, mouse.pos.x, mouse.pos.y }) catch "unknown";
        const mouse_pos_sentinel = sliceToSentinel(allocator, mouse_pos_text);
        Draw.text(allocator, font, mouse_pos_sentinel, pos.*, .{ .font_size = font_size });
        allocator.free(mouse_pos_text);
        allocator.free(mouse_pos_sentinel);
        pos.y += 32;
        pos.x = @as(f32, @floatFromInt(init_pos_x));

        label = "-- Mouse Scroll:";
        const mouse_scroll_text = std.fmt.allocPrint(allocator, "{s} {d}, {d}", .{ label, mouse.scroll.x, mouse.scroll.y }) catch "unknown";
        const mouse_scroll_sentinel = sliceToSentinel(allocator, mouse_scroll_text);
        Draw.text(allocator, font, mouse_scroll_sentinel, pos.*, .{ .font_size = font_size });
        allocator.free(mouse_scroll_text);
        allocator.free(mouse_scroll_sentinel);
    }

    fn drawMapScreen(allocator: std.mem.Allocator, pos: rl.Vector2, map: Map, font: ?rl.Font) void {
        _ = allocator;
        _ = pos;
        _ = map;
        _ = font;
    }

    pub fn init() Dev {
        return Dev{};
    }

    pub fn update(self: *Dev, app: *App) void {
        self.keyboard_input_timer.update(rl.getFrameTime());
        if (self.keyboard_input_timer.state == .Running) return;
        var kb = app.*.input_handler.keyboard;
        if (self.active_screen != null) {
            if (kb.activeKeysInclude(&.{.Escape}, .{})) {
                self.active_screen = null;
                return;
            }
            if (kb.activeKeysInclude(&.{ .LeftControl, .Zero }, .{ .filter = .And })) self.active_screen = 0;
            if (kb.activeKeysInclude(&.{ .LeftControl, .One }, .{ .filter = .And })) self.active_screen = 1;
            if (kb.activeKeysInclude(&.{ .LeftControl, .Two }, .{ .filter = .And })) self.active_screen = 2;
            if (kb.activeKeysInclude(&.{ .LeftControl, .Three }, .{ .filter = .And })) self.active_screen = 3;
            if (kb.activeKeysInclude(&.{ .LeftControl, .Four }, .{ .filter = .And })) self.active_screen = 4;
            if (kb.activeKeysInclude(&.{ .LeftControl, .Five }, .{ .filter = .And })) self.active_screen = 5;
            if (kb.activeKeysInclude(&.{ .LeftControl, .Six }, .{ .filter = .And })) self.active_screen = 6;
            if (kb.activeKeysInclude(&.{ .LeftControl, .Seven }, .{ .filter = .And })) self.active_screen = 7;
            if (kb.activeKeysInclude(&.{ .LeftControl, .Eight }, .{ .filter = .And })) self.active_screen = 8;
            if (kb.activeKeysInclude(&.{ .LeftControl, .Nine }, .{ .filter = .And })) self.active_screen = 9;
            if (kb.activeKeysInclude(&.{.LeftControl}, .{})) {
                if (kb.activeKeysInclude(&.{ .One, .Two, .Three }, .{})) return self.keyboard_input_timer.start();
            }
        } else {
            // Ctrl+D key combination opens the developer screen
            if (kb.activeKeysInclude(&.{ .LeftControl, .D }, .{ .filter = .And })) {
                self.active_screen = 0;
                self.keyboard_input_timer.start();
                return;
            }
        }
    }
};
