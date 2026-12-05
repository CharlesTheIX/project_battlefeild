const std = @import("std");
const rl = @import("raylib");
const Draw = @import("draw.zig").Draw;
const Mouse = @import("mouse.zig").Mouse;
const getScreenDimensions = @import("utils.zig").getScreenDimensions;

pub const MainHub = struct {
    mouse_over: bool = false,
    placement: MainHubPlacement = .Left,
    content_rec: rl.Rectangle = .init(0, 0, 0, 0),
    background_rec: rl.Rectangle = .init(0, 0, 0, 0),

    pub fn deinit(self: *MainHub) void {
        _ = self;
    }

    pub fn draw(self: *MainHub) void {
        Draw.rectangle(self.background_rec, .{ .color = rl.Color.white.alpha(0.3), .has_border = true, .border_thickness = 4.0, .border_color = rl.Color.white.alpha(0.5) });
        Draw.rectangle(self.content_rec, .{ .color = rl.Color.red });
    }

    pub fn init() MainHub {
        var main_hub = MainHub{};
        main_hub.resize();
        return main_hub;
    }

    pub fn resize(self: *MainHub) void {
        const bg_pad: f32 = 32;
        const cnt_pad: f32 = 16;
        const screen = getScreenDimensions();
        const bg_width = @as(f32, @divFloor(screen.x, 8));
        const bg_x = if (self.placement == .Right) screen.x - bg_width - bg_pad else bg_pad;
        const bg_rec = rl.Rectangle.init(bg_x, bg_pad, bg_width, screen.y - bg_pad * 2);
        const cnt_rec = rl.Rectangle.init(bg_rec.x + cnt_pad, bg_rec.y + cnt_pad, bg_rec.width - cnt_pad * 2, bg_rec.height - cnt_pad * 2);
        self.content_rec = cnt_rec;
        self.background_rec = bg_rec;
    }

    pub fn update(self: *MainHub, mouse_ptr: *Mouse) void {
        const mouse_pos = mouse_ptr.*.pos;
        if (rl.checkCollisionPointRec(mouse_pos, self.background_rec)) {
            self.mouse_over = true;
        } else self.mouse_over = false;
    }
};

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
