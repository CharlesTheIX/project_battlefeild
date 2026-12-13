const std = @import("std");

pub const SpriteMovementType = enum {
    FreeFourFrame,
    FreeEightFrame,
    Tiled,
    pub fn fromSlice(s: []const u8) ?SpriteMovementType {
        if (std.mem.eql(u8, s, "Tiled")) return .Tiled;
        if (std.mem.eql(u8, s, "FreeFourFrame")) return .FreeFourFrame;
        if (std.mem.eql(u8, s, "FreeEightFrame")) return .FreeEightFrame;
    }
    pub fn toSlice(self: SpriteMovementType, opts: struct { case: enum { Upper, Lower } = .Upper }) []const u8 {
        const c = opts.case;
        return switch (self) {
            .Tiled => if (c == .Upper) "TILED" else "tiled",
            .FreeFourFrame => if (c == .Upper) "FREE FOUR FRAME" else "free four frame",
            .FreeEightFrame => if (c == .Upper) "FREE EIGHT FRAME" else "free eight frame",
        };
    }
};
