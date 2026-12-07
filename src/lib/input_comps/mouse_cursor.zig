const rl = @import("raylib");

pub const MouseCursor = enum {
    Arrow,
    Ibeam,
    Default,
    ResizeEW,
    ResizeNS,
    Crosshair,
    ResizeALL,
    ResizeNWSE,
    ResizeNESW,
    NotAllowed,
    PointingHand,
    pub fn arr() []const MouseCursor {
        return &[_]MouseCursor{ .Arrow, .Ibeam, .Default, .ResizeEW, .ResizeNS, .Crosshair, .ResizeALL, .ResizeNWSE, .ResizeNESW, .NotAllowed, .PointingHand };
    }
    pub fn fromRl(rlCursor: rl.MouseCursor) ?MouseCursor {
        return switch (rlCursor) {
            .arrow => .Arrow,
            .ibeam => .Ibeam,
            .default => .Default,
            .resize_ew => .ResizeEW,
            .resize_ns => .ResizeNS,
            .crosshair => .Crosshair,
            .resize_all => .ResizeALL,
            .resize_nwse => .ResizeNWSE,
            .resize_nesw => .ResizeNESW,
            .not_allowed => .NotAllowed,
            .pointing_hand => .PointingHand,
            else => null,
        };
    }
    pub fn toRl(self: MouseCursor) rl.MouseCursor {
        return switch (self) {
            .Arrow => .arrow,
            .Ibeam => .ibeam,
            .Default => .default,
            .ResizeEW => .resize_ew,
            .ResizeNS => .resize_ns,
            .Crosshair => .crosshair,
            .ResizeALL => .resize_all,
            .ResizeNWSE => .resize_nwse,
            .ResizeNESW => .resize_nesw,
            .NotAllowed => .not_allowed,
            .PointingHand => .pointing_hand,
        };
    }
    pub fn toSlice(self: MouseCursor, opts: struct { case: enum { Upper, Lower } = .Upper }) []const u8 {
        const c = opts.case;
        return switch (self) {
            .Arrow => if (c == .Upper) "Arrow" else "arrow",
            .Ibeam => if (c == .Upper) "Ibeam" else "ibeam",
            .Default => if (c == .Upper) "Default" else "default",
            .ResizeEW => if (c == .Upper) "ResizeEW" else "resize_ew",
            .ResizeNS => if (c == .Upper) "ResizeNS" else "resize_ns",
            .Crosshair => if (c == .Upper) "Crosshair" else "crosshair",
            .ResizeALL => if (c == .Upper) "ResizeALL" else "resize_all",
            .ResizeNWSE => if (c == .Upper) "ResizeNWSE" else "resize_nwse",
            .ResizeNESW => if (c == .Upper) "ResizeNESW" else "resize_nesw",
            .NotAllowed => if (c == .Upper) "NotAllowed" else "not_allowed",
            .PointingHand => if (c == .Upper) "PointingHand" else "pointing_hand",
        };
    }
};
