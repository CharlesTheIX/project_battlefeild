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
    pub fn toSlice(self: SpriteMovementType) []const u8 {
        return switch (self) {
            .Tiled => "Tiled",
            .FreeFourFrame => "FreeFourFrame",
            .FreeEightFrame => "FreeEightFrame",
        };
    }
};
