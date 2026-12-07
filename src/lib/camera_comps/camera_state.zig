pub const CameraState = enum {
    Free,
    Fixed,
    Follow,
    pub fn toSlice(self: CameraState, opts: struct { case: enum { Upper, Lower } = .Upper }) []const u8 {
        const c = opts.case;
        return switch (self) {
            .Free => if (c == .Upper) "Free" else "free",
            .Fixed => if (c == .Upper) "Fixed" else "fixed",
            .Follow => if (c == .Upper) "Follow" else "follow",
        };
    }
};
