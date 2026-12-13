const rl = @import("raylib");

pub const SpriteState = enum {
    Idle,
    Walk,
    Run,
    Rest,
    pub fn toSlice(self: SpriteState, opts: struct { case: enum { Upper, Lower } = .Upper }) []const u8 {
        const c = opts.case;
        return switch (self) {
            .Run => if (c == .Upper) "RUN" else "run",
            .Idle => if (c == .Upper) "IDLE" else "idle",
            .Walk => if (c == .Upper) "WALK" else "walk",
            .Rest => if (c == .Upper) "REST" else "rest",
        };
    }
};
