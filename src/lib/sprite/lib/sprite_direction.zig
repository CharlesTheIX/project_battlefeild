const rl = @import("raylib");

pub const SpriteDirection = enum {
    Up,
    Down,
    Left,
    Right,
    UpLeft,
    UpRight,
    DownLeft,
    DownRight,
    pub fn fromVector2(v: rl.Vector2) ?SpriteDirection {
        if (v.x == 0 and v.y < 0) return .Up;
        if (v.x == 0 and v.y > 0) return .Down;
        if (v.x < 0 and v.y == 0) return .Left;
        if (v.x > 0 and v.y == 0) return .Right;
        if (v.x < 0 and v.y < 0) return .UpLeft;
        if (v.x > 0 and v.y < 0) return .UpRight;
        if (v.x < 0 and v.y > 0) return .DownLeft;
        if (v.x > 0 and v.y > 0) return .DownRight;
        return null;
    }
    pub fn toSlice(self: SpriteDirection, opts: struct { case: enum { Upper, Lower } = .Upper }) []const u8 {
        const c = opts.case;
        return switch (self) {
            .Up => if (c == .Upper) "UP" else "up",
            .Down => if (c == .Upper) "DOWN" else "down",
            .Left => if (c == .Upper) "LEFT" else "left",
            .Right => if (c == .Upper) "RIGHT" else "right",
            .UpLeft => if (c == .Upper) "UP LEFT" else "up left",
            .UpRight => if (c == .Upper) "UP RIGHT" else "up right",
            .DownLeft => if (c == .Upper) "DOWN LEFT" else "down left",
            .DownRight => if (c == .Upper) "DOWN RIGHT" else "down right",
        };
    }
};
