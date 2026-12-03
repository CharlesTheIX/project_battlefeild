const rl = @import("raylib");
const AssetData = @import("assets.zig").AssetData;
const getTileDimensions = @import("utils.zig").getTileDimensions;

pub const Map = struct {
    tile_count_x: u32 = 0,
    tile_count_y: u32 = 0,
    init_tile_focus: rl.Vector2 = .zero(),

    pub fn deinit(self: *Map) void {
        _ = self;
    }

    pub fn draw(self: *const Map) void {
        if (self.tile_count_x == 0) return;
        if (self.tile_count_y == 0) return;
        rl.drawRectangleRec(self.getMapRect(.{}), .blue);
        rl.drawRectanglePro(self.getMapRect(.{}), self.getMapCentre(), 0.0, .red);
        var x: u32 = 0;
        while (true) : (x += 1) {
            const offset_f32: f32 = @as(f32, @floatFromInt(x));
            const tile_count_y_f32: f32 = @as(f32, @floatFromInt(self.tile_count_y));
            const start = self.tileToWorld(.init(offset_f32, 0));
            const end = self.tileToWorld(.init(offset_f32, tile_count_y_f32));
            rl.drawLineV(start, end, .green);
            if (x == self.tile_count_x) break;
        }

        var y: u32 = 0;
        while (true) : (y += 1) {
            const offset_f32: f32 = @as(f32, @floatFromInt(y));
            const tile_count_x_f32: f32 = @as(f32, @floatFromInt(self.tile_count_x));
            const start = self.tileToWorld(.init(0, offset_f32));
            const end = self.tileToWorld(.init(tile_count_x_f32, offset_f32));
            rl.drawLineV(start, end, .green);
            if (y == self.tile_count_y) break;
        }
    }

    pub fn init(asset_data: AssetData) Map {
        const map_data = asset_data.toMapData();
        if (map_data) |d| return Map{ .tile_count_x = d.tile_count_x, .tile_count_y = d.tile_count_y, .init_tile_focus = d.init_tile_focus };
        return Map{};
    }

    pub fn tileToWorld(self: *const Map, tile: rl.Vector2) rl.Vector2 {
        const tile_count_x_f32: f32 = @as(f32, @floatFromInt(self.tile_count_x));
        const tile_count_y_f32: f32 = @as(f32, @floatFromInt(self.tile_count_y));
        const x = tile.x - tile_count_x_f32 * 0.5;
        const y = tile.y - tile_count_y_f32 * 0.5;
        const tile_dims = getTileDimensions();
        return rl.Vector2.init((x - y) * tile_dims.x * 0.5, (x + y) * tile_dims.y * 0.5);
    }

    pub fn getMapRect(self: *const Map, opts: struct { buffer_x: u32 = 0, buffer_y: u32 = 0 }) rl.Rectangle {
        const tile_dims = getTileDimensions();
        const tile_count_x_f32 = @as(f32, @floatFromInt(self.tile_count_x + opts.buffer_x));
        const tile_count_y_f32 = @as(f32, @floatFromInt(self.tile_count_y + opts.buffer_y));
        const width = (tile_count_x_f32 + tile_count_y_f32) * tile_dims.x * 0.5;
        const height = (tile_count_x_f32 + tile_count_y_f32) * tile_dims.y * 0.5;
        return rl.Rectangle.init(0, 0, width, height);
    }

    pub fn getMapCentre(self: *const Map) rl.Vector2 {
        const tile_dims = getTileDimensions();
        const tile_count_x_f32 = @as(f32, @floatFromInt(self.tile_count_x));
        const tile_count_y_f32: f32 = @as(f32, @floatFromInt(self.tile_count_y));
        const centre_x = (tile_count_x_f32 * tile_dims.x * 0.5);
        const centre_y = (tile_count_y_f32 * tile_dims.y * 0.5);
        return self.tileToWorld(.init(centre_x, centre_y));
    }
};
