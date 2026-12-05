const std = @import("std");
const rl = @import("raylib");
const Draw = @import("draw.zig").Draw;
const getScreenDimensions = @import("utils.zig").getScreenDimensions();

pub const MainHub = struct {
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
        const bg_padding: f32 = 32;
        const cnt_padding: f32 = 16;
        const screen = getScreenDimensions();
        const bg_rec = rl.Rectangle.init(bg_padding, bg_padding, @as(f32, @divFloor(screen.width, 5)), screen.height - bg_padding * 2);
        const cnt_rec = rl.Rectangle.init(bg_rec.x + cnt_padding, bg_rec.y + cnt_padding, bg_rec.width - cnt_padding * 2, bg_rec.height - cnt_padding * 2);
        self.content_rec = cnt_rec;
        self.background_rec = bg_rec;
    }

    pub fn update(self: *MainHub) void {
        _ = self;
    }
};
