const rl = @import("raylib");

pub const MouseClick = enum {
    Left,
    Right,
    Middle,
    pub fn arr() []const MouseClick {
        return &[_]MouseClick{ .Left, .Right, .Middle };
    }
    pub fn toRl(self: MouseClick) rl.MouseButton {
        return switch (self) {
            .Left => rl.MouseButton.left,
            .Right => rl.MouseButton.right,
            .Middle => rl.MouseButton.middle,
        };
    }
    pub fn toSlice(self: MouseClick, opts: struct { case: enum { Upper, Lower } = .Upper }) []const u8 {
        const c = opts.case;
        return switch (self) {
            .Left => if (c == .Upper) "Left" else "left",
            .Right => if (c == .Upper) "Right" else "right",
            .Middle => if (c == .Upper) "Middle" else "middle",
        };
    }
};
