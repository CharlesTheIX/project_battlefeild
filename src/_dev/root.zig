const std = @import("std");
const rl = @import("raylib");
const App = @import("../root.zig").App;
const Timer = @import("../lib/timer.zig").Timer;

pub const Dev = struct {
    active_screen: ?u8 = null,
    keyboard_input_timer: Timer = Timer.init(1.0),

    pub fn deinit(self: *Dev) void {
        _ = self;
    }

    pub fn draw(self: *Dev, app: *App) void {
        if (self.active_screen == null) return;
        _ = app;
        const background_rec = rl.Rectangle.init(0, 0, @as(f32, @floatFromInt(rl.getScreenWidth())), @as(f32, @floatFromInt(rl.getScreenHeight())));
        const background_color = rl.Color.white.alpha(0.5);
        rl.drawRectangleRec(background_rec, background_color);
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
            if (kb.activeKeysInclude(&.{.One}, .{})) self.active_screen = 1;
            if (kb.activeKeysInclude(&.{.Two}, .{})) self.active_screen = 2;
            if (kb.activeKeysInclude(&.{.Three}, .{})) self.active_screen = 3;
            if (kb.activeKeysInclude(&.{ .One, .Two, .Three }, .{})) return self.keyboard_input_timer.start();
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
