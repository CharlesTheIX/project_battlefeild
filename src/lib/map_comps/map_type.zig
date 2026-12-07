const std = @import("std");

pub const MapType = enum {
    Invalid,
    Isometric,
    Orthographic,
    pub fn fromSlice(slice: []const u8) MapType {
        if (std.mem.eql(u8, slice, "isometric")) return .Isometric;
        if (std.mem.eql(u8, slice, "orthographic")) return .Orthographic;
        return .Invalid;
    }
    pub fn toSlice(self: MapType, opts: struct { case: enum { Upper, Lower } = .Upper }) []const u8 {
        const c = opts.case;
        return switch (self) {
            .Isometric => if (c == .Upper) "Isometric" else "isometric",
            .Orthographic => if (c == .Upper) "Orthographic" else "orthographic",
            .Invalid => if (c == .Upper) "Invalid" else "invalid",
        };
    }
};
