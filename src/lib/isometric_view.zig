const rl = @import("raylib");

pub const MapView = struct {
    width: u32 = 200,
    height: u32 = 200,
    tile_width: f32 = 32,

    pub fn deinit(self: *MapView) void {
        _ = self;
    }

    pub fn draw(self: *const MapView) void {
        if (self.width == 0 or self.height == 0) return;

        const width: f32 = @floatFromInt(self.width);
        const height: f32 = @floatFromInt(self.height);
        const half_width = self.tile_width * 0.5;
        const half_height = self.tile_width * 0.25;
        const screen_width: f32 = @floatFromInt(rl.getScreenWidth());
        const screen_height: f32 = @floatFromInt(rl.getScreenHeight());
        const origin = rl.Vector2.init(
            screen_width * 0.5 - (width - height) * half_width * 0.5,
            (screen_height - (width + height) * half_height) * 0.5,
        );

        var x: u32 = 0;
        while (true) : (x += 1) {
            const offset: f32 = @floatFromInt(x);
            const start = rl.Vector2.init(origin.x + offset * half_width, origin.y + offset * half_height);
            const end = rl.Vector2.init(start.x - height * half_width, start.y + height * half_height);
            rl.drawLineV(start, end, .green);
            if (x == self.width) break;
        }

        var y: u32 = 0;
        while (true) : (y += 1) {
            const offset: f32 = @floatFromInt(y);
            const start = rl.Vector2.init(origin.x - offset * half_width, origin.y + offset * half_height);
            const end = rl.Vector2.init(start.x + width * half_width, start.y + width * half_height);
            rl.drawLineV(start, end, .green);
            if (y == self.height) break;
        }
    }

    pub fn init() MapView {
        return MapView{};
    }
};
