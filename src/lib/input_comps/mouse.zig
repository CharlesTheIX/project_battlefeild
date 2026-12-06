const std = @import("std");
const rl = @import("raylib");
const Camera = @import("../camera.zig");

pub const Mouse = struct {
    pos: rl.Vector2,
    scroll: rl.Vector2,
    next_click_id: u64 = 0,
    cursor: MouseCursor = .Default,
    applied_cursor: MouseCursor = .Default,
    active_clicks: std.AutoHashMap(MouseClick, u64),

    pub fn activeClicksInclude(self: *Mouse, clicks: []const MouseClick, opts: struct { filter: enum { And, Or } = .Or }) bool {
        switch (opts.filter) {
            .And => {
                for (clicks) |click| {
                    if (self.active_clicks.get(click) == null) return false;
                }
                return true;
            },
            .Or => {
                for (clicks) |click| {
                    if (self.active_clicks.get(click) != null) return true;
                }
                return false;
            },
        }
    }

    pub fn applyCursor(self: *Mouse) void {
        if (self.cursor == self.applied_cursor) return;
        self.applied_cursor = self.cursor;
        rl.setMouseCursor(self.cursor.toRl());
    }

    pub fn deinit(self: *Mouse) void {
        self.next_click_id = 0;
        self.active_clicks.deinit();
    }

    pub fn getMouseWorldPos(self: *Mouse, rl_camera: rl.Camera2D) rl.Vector2 {
        return rl.getScreenToWorld2D(self.pos, rl_camera);
    }

    pub fn init(allocator: std.mem.Allocator) Mouse {
        return Mouse{
            .pos = rl.getMousePosition(),
            .scroll = rl.getMouseWheelMoveV(),
            .active_clicks = std.AutoHashMap(MouseClick, u64).init(allocator),
        };
    }

    pub fn mostRecentClick(self: *Mouse) ?MouseClick {
        var most_recent_time: u64 = 0;
        var most_recent_click: ?MouseClick = null;
        var active_clicks_it = self.active_clicks.iterator();
        while (active_clicks_it.next()) |entry| {
            if (entry.value_ptr.* > most_recent_time) {
                most_recent_click = entry.key_ptr.*;
                most_recent_time = entry.value_ptr.*;
            }
        }
        return most_recent_click;
    }

    pub fn setCursor(self: *Mouse, cursor: MouseCursor) void {
        self.cursor = cursor;
    }

    pub fn update(self: *Mouse) void {
        self.cursor = .Default;
        self.pos = rl.getMousePosition();
        self.scroll = rl.getMouseWheelMoveV();
        for (MouseClick.arr()) |click| {
            const is_down = rl.isMouseButtonDown(click.toRl());
            if (is_down) {
                if (self.active_clicks.get(click) == null) {
                    self.next_click_id += 1;
                    _ = self.active_clicks.put(click, self.next_click_id) catch {};
                }
            } else _ = self.active_clicks.remove(click);
        }
    }
};

pub const MouseClick = enum {
    Left,
    Right,
    Middle,
    pub fn arr() []const MouseClick {
        return &[_]MouseClick{ .Left, .Right, .Middle };
    }
    pub fn toRl(self: MouseClick) rl.MouseButton {
        return switch (self) {
            .Left => rl.MouseButton.left,
            .Right => rl.MouseButton.right,
            .Middle => rl.MouseButton.middle,
        };
    }
    pub fn toSlice(self: MouseClick, opts: struct { case: enum { Upper, Lower } = .Upper }) []const u8 {
        const c = opts.case;
        return switch (self) {
            .Left => if (c == .Upper) "Left" else "left",
            .Right => if (c == .Upper) "Right" else "right",
            .Middle => if (c == .Upper) "Middle" else "middle",
        };
    }
};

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
