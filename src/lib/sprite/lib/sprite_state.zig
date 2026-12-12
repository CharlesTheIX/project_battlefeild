const rl = @import("raylib");

pub const SpriteState = enum {
    Idle,
    Walk,
    Run,
    Rest,
    pub fn toSlice(self: SpriteState) []const u8 {
        return switch (self) {
            .Idle => "Idle",
            .Walk => "Walk",
            .Run => "Run",
            .Rest => "Rest",
        };
    }
};
