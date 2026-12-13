const std = @import("std");

pub const _dev = @import("_dev.zig"); // DEV ONLY
pub const utils = @import("utils.zig");
pub const Mouse = @import("lib/mouse.zig").Mouse;
pub const Keyboard = @import("lib/keyboard.zig").Keyboard;
pub const MouseClick = @import("lib/mouse_click.zig").MouseClick;
pub const KeyboardKey = @import("lib/keyboard_key.zig").KeyboardKey;
pub const MouseCursor = @import("lib/mouse_cursor.zig").MouseCursor;

pub const InputHandler = struct {
    mouse: Mouse,
    keyboard: Keyboard,

    pub fn deinit(self: *InputHandler) void {
        self.mouse.deinit();
        self.keyboard.deinit();
    }

    pub fn init(allocator: std.mem.Allocator) InputHandler {
        return InputHandler{
            .mouse = Mouse.init(allocator),
            .keyboard = Keyboard.init(allocator),
        };
    }

    pub fn update(self: *InputHandler) void {
        self.mouse.update();
        self.keyboard.update();
    }
};
