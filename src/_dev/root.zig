const std = @import("std");
const rl = @import("raylib");
const App = @import("../root.zig").App;
const Timer = @import("../lib/timer/root.zig").Timer;
const drawRectangle = @import("../lib/draw/root.zig").drawRectangle;
const drawInitScreen = @import("../_dev/draw_init_screen.zig").drawInitScreen;
const drawMapScreen = @import("../_dev/draw_map_screen.zig").drawMapScreen;
const drawCameraScreen = @import("../_dev/draw_camera_screen.zig").drawCameraScreen;
const drawMainHubScreen = @import("../_dev/draw_main_hub_screen.zig").drawMainHubScreen;
const drawMiniMapScreen = @import("../_dev/draw_mini_map_screen.zig").drawMiniMapScreen;
const drawInputHandlerScreen = @import("../_dev/draw_input_handler_screen.zig").drawInputHandlerScreen;

const init_pos_x: u8 = 16;
const init_pos_y: u8 = 16;

pub const Dev = struct {
    active_screen: ?u8 = null,
    frame_arena: std.heap.ArenaAllocator,
    keyboard_input_timer: Timer = .init(0.3),

    pub fn deinit(self: *Dev) void {
        self.frame_arena.deinit();
    }

    pub fn draw(self: *Dev, app_ptr: *App) void {
        if (self.active_screen) |screen| {
            const background_rec = rl.Rectangle.init(0, 0, @as(f32, @floatFromInt(rl.getScreenWidth())), @as(f32, @floatFromInt(rl.getScreenHeight())));
            const background_color = rl.Color.black.alpha(0.7);
            drawRectangle(background_rec, .{ .color = background_color });
            var pos = rl.Vector2.init(@as(f32, @floatFromInt(init_pos_x)), @as(f32, @floatFromInt(init_pos_y)));
            const font = app_ptr.*.font;
            const map_ptr = &app_ptr.*.map;
            const camera_ptr = &app_ptr.*.camera;
            const main_hub_ptr = &app_ptr.*.main_hub;
            const mini_map_ptr = &app_ptr.*.mini_map;
            const allocator = self.frame_arena.allocator();
            const input_handler_ptr = &app_ptr.*.input_handler;
            switch (screen) {
                0 => drawInitScreen(allocator, &pos, font),
                1 => drawInputHandlerScreen(allocator, &pos, input_handler_ptr, font, init_pos_x),
                2 => drawCameraScreen(allocator, &pos, camera_ptr, font),
                3 => drawMapScreen(allocator, &pos, map_ptr, input_handler_ptr, camera_ptr, font),
                4 => drawMainHubScreen(allocator, &pos, main_hub_ptr, font),
                5 => drawMiniMapScreen(allocator, &pos, mini_map_ptr, font),
                else => {},
            }
            const reset_frame_arena = self.frame_arena.reset(.retain_capacity);
            if (!reset_frame_arena) std.log.warn("Failed to retain developer overlay arena capacity", .{});
        }
    }

    pub fn init(allocator: std.mem.Allocator) Dev {
        return Dev{ .frame_arena = std.heap.ArenaAllocator.init(allocator) };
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
