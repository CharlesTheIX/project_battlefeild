pub const _dev = @import("_dev.zig"); //DEV ONLY
pub const utils = @import("utils.zig");

pub const MessageBox = struct {
    pub fn deinit(self: *MessageBox) void {
        _ = self;
    }

    pub fn draw(self: *MessageBox) void {
        _ = self;
    }

    pub fn init() MessageBox {
        return MessageBox{};
    }

    pub fn resize(self: *MessageBox) void {
        _ = self;
    }

    pub fn update(self: *MessageBox) void {
        _ = self;
    }
};
