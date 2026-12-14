pub const MainHubPlacement = enum {
    Left,
    Right,
    pub fn toSlice(self: MainHubPlacement, opts: struct { case: enum { Upper, Lower } = .Upper }) []const u8 {
        const c = opts.case;
        return switch (self) {
            .Left => if (c == .Upper) "Left" else "left",
            .Right => if (c == .Upper) "Right" else "right",
        };
    }
};
