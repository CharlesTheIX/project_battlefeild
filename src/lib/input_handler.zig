const std = @import("std");
const Mouse = @import("mouse.zig").Mouse;
const Keyboard = @import("keyboard.zig").Keyboard;

// Input Handler ------------------------------------------------------------------------------------------------------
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
