const rl = @import("raylib");
const AssetData = @import("assets.zig").AssetData;

pub const Map = struct {
    width: ?u32 = null,
    height: ?u32 = null,
    tile_width: f32 = 32,
    init_tile_focus: ?rl.Vector2 = null,

    pub fn deinit(self: *Map) void {
        _ = self;
    }

    pub fn draw(self: *const Map) void {
        if (self.width) |w| {
            if (w == 0) return;
            if (self.height) |h| {
                if (h == 0) return;
                var x: u32 = 0;
                while (true) : (x += 1) {
                    const height: f32 = @floatFromInt(h);
                    const offset: f32 = @floatFromInt(x);
                    const start = self.tileToWorld(.init(offset, 0));
                    const end = self.tileToWorld(.init(offset, height));
                    rl.drawLineV(start, end, .green);
                    if (x == w) break;
                }

                var y: u32 = 0;
                while (true) : (y += 1) {
                    const width: f32 = @floatFromInt(w);
                    const offset: f32 = @floatFromInt(y);
                    const start = self.tileToWorld(.init(0, offset));
                    const end = self.tileToWorld(.init(width, offset));
                    rl.drawLineV(start, end, .green);
                    if (y == h) break;
                }
            }
        }
    }

    pub fn init(asset_data: AssetData) Map {
        const map_data = asset_data.toMapData();
        if (map_data) |data| return Map{ .width = data.width, .height = data.height, .init_tile_focus = data.init_tile_focus };
        return Map{};
    }

    pub fn tileToWorld(self: *const Map, tile: rl.Vector2) rl.Vector2 {
        const width: f32 = @floatFromInt(self.width orelse 0);
        const height: f32 = @floatFromInt(self.height orelse 0);
        const x = tile.x - width * 0.5;
        const y = tile.y - height * 0.5;
        return rl.Vector2.init((x - y) * self.tile_width * 0.5, (x + y) * self.tile_width * 0.25);
    }
};
