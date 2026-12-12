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
    pub fn toSlice(self: SpriteDirection) []const u8 {
        return switch (self) {
            .Up => "Up",
            .Down => "Down",
            .Left => "Left",
            .Right => "Right",
            .UpLeft => "UpLeft",
            .UpRight => "UpRight",
            .DownLeft => "DownLeft",
            .DownRight => "DownRight",
        };
    }
};
