const std = @import("std");
const rl = @import("raylib");
const MouseClick = @import("mouse_click.zig").MouseClick;
const Camera = @import("../camera_comps/camera.zig").Camera;
const MouseCursor = @import("mouse_cursor.zig").MouseCursor;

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
