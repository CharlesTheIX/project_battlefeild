const std = @import("std");
const rl = @import("raylib");
const Camera = @import("../../camera/root.zig").Camera;
const MouseClick = @import("mouse_click.zig").MouseClick;
const MouseCursor = @import("mouse_cursor.zig").MouseCursor;

pub const Mouse = struct {
    pos: rl.Vector2,
    scroll: rl.Vector2,
    next_click_id: u64 = 0,
    cursor: MouseCursor = .Default,
    applied_cursor: MouseCursor = .Default,
    active_clicks: std.AutoHashMap(MouseClick, u64),

    pub fn applyCursor(self: *Mouse) void {
        if (self.cursor == self.applied_cursor) return;
        self.applied_cursor = self.cursor;
        rl.setMouseCursor(self.cursor.toRl());
    }

    pub fn deinit(self: *Mouse) void {
        self.next_click_id = 0;
        self.active_clicks.deinit();
    }

    pub fn init(allocator: std.mem.Allocator) Mouse {
        return Mouse{
            .pos = rl.getMousePosition(),
            .scroll = rl.getMouseWheelMoveV(),
            .active_clicks = std.AutoHashMap(MouseClick, u64).init(allocator),
        };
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
