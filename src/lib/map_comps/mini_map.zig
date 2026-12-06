const std = @import("std");
const rl = @import("raylib");
const Draw = @import("../draw.zig").Draw;

pub const MiniMap = struct {
    pad: u8 = 8,
    mouse_over: bool = false,
    placement: MiniMapPlacement = .Right,
    background_rec: rl.Rectangle = .init(0, 0, 0, 0),

    pub fn draw(self: *const MiniMap) void {
        _ = self;
    }

    pub fn deinit(self: *MiniMap) void {
        _ = self;
    }

    pub fn init() MiniMap {
        return MiniMap{};
    }

    pub fn update(self: *MiniMap) void {
        _ = self;
    }
};

pub const MiniMapPlacement = enum {
    Left,
    Right,
    pub fn toSlice(self: MiniMapPlacement, opts: struct { case: enum { Upper, Lower } = .Upper }) []const u8 {
        const c = opts.case;
        return switch (self) {
            .Left => if (c == .Upper) "Left" else "left",
            .Right => if (c == .Upper) "Right" else "right",
        };
    }
};
