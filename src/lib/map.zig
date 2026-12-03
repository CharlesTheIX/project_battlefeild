const rl = @import("raylib");
const Camera = @import("camera.zig").Camera;
const AssetData = @import("assets.zig").AssetData;
const InputHandler = @import("input_handler.zig").InputHandler;
const getTileDimensions = @import("utils.zig").getTileDimensions;

pub const Map = struct {
    tile_count_x: u32 = 0,
    tile_count_y: u32 = 0,
    hovered_tile: ?rl.Vector2 = null,
    init_tile_focus: rl.Vector2 = .zero(),

    pub fn deinit(self: *Map) void {
        _ = self;
    }

    pub fn draw(self: *const Map) void {
        if (self.tile_count_x == 0) return;
        if (self.tile_count_y == 0) return;
        self.drawBackground();
        self.drawHoveredTile();
        self.drawTileGrid();
    }

    fn drawBackground(self: *const Map) void {
        rl.drawRectanglePro(self.getMapRect(.{}), .zero(), 0.0, rl.Color.white.alpha(0.3));
    }

    fn drawHoveredTile(self: *const Map) void {
        if (self.hovered_tile) |tile| {
            const top = self.tileToWorld(tile);
            const color = rl.Color.orange.alpha(0.3);
            const left = self.tileToWorld(tile.add(.init(0, 1)));
            const right = self.tileToWorld(tile.add(.init(1, 0)));
            const bottom = self.tileToWorld(tile.add(.init(1, 1)));
            rl.drawTriangle(top, left, bottom, color);
            rl.drawTriangle(top, bottom, right, color);
        }
    }

    fn drawTileGrid(self: *const Map) void {
        var x: u32 = 0;
        var y: u32 = 0;
        const color = rl.Color.orange.alpha(0.3);
        while (true) : (x += 1) {
            const offset_f32: f32 = @as(f32, @floatFromInt(x));
            const tile_count_y_f32: f32 = @as(f32, @floatFromInt(self.tile_count_y));
            const start = self.tileToWorld(.init(offset_f32, 0));
            const end = self.tileToWorld(.init(offset_f32, tile_count_y_f32));
            rl.drawLineV(start, end, color);
            if (x == self.tile_count_x) break;
        }
        while (true) : (y += 1) {
            const offset_f32: f32 = @as(f32, @floatFromInt(y));
            const tile_count_x_f32: f32 = @as(f32, @floatFromInt(self.tile_count_x));
            const start = self.tileToWorld(.init(0, offset_f32));
            const end = self.tileToWorld(.init(tile_count_x_f32, offset_f32));
            rl.drawLineV(start, end, color);
            if (y == self.tile_count_y) break;
        }
    }

    pub fn getMapRect(self: *const Map, opts: struct { buffer_tiles_x: u32 = 0, buffer_tiles_y: u32 = 0 }) rl.Rectangle {
        const tile_dims = getTileDimensions();
        const tile_count_x_f32 = @as(f32, @floatFromInt(self.tile_count_x + opts.buffer_tiles_x));
        const tile_count_y_f32 = @as(f32, @floatFromInt(self.tile_count_y + opts.buffer_tiles_y));
        const width = (tile_count_x_f32 + tile_count_y_f32) * tile_dims.x * 0.5;
        const height = (tile_count_x_f32 + tile_count_y_f32) * tile_dims.y * 0.5;
        return rl.Rectangle.init(0, 0, width, height);
    }

    pub fn getMapCentre(self: *const Map) rl.Vector2 {
        const tile_count_x_f32 = @as(f32, @floatFromInt(self.tile_count_x));
        const tile_count_y_f32: f32 = @as(f32, @floatFromInt(self.tile_count_y));
        return self.tileToWorld(.init(tile_count_x_f32 * 0.5, tile_count_y_f32 * 0.5));
    }

    pub fn init(asset_data: AssetData) Map {
        const map_data = asset_data.toMapData();
        if (map_data) |d| return Map{ .tile_count_x = d.tile_count_x, .tile_count_y = d.tile_count_y, .init_tile_focus = d.init_tile_focus };
        return Map{};
    }

    fn mousePosToMapTile(self: *const Map, input_handler_ptr: *InputHandler, rl_camera: rl.Camera2D) ?rl.Vector2 {
        const tile_dims = getTileDimensions();
        const tile_count_x_f32 = @as(f32, @floatFromInt(self.tile_count_x));
        const tile_count_y_f32 = @as(f32, @floatFromInt(self.tile_count_y));
        const world_pos = input_handler_ptr.*.mouse.getMouseWorldPos(rl_camera);
        const y = world_pos.y / (tile_dims.y * 0.5);
        const x = world_pos.x / (tile_dims.x * 0.5) - tile_count_y_f32;
        const tile = rl.Vector2.init(@floor((x + y) * 0.5), @floor((y - x) * 0.5));
        const tile_out_of_x_bounds = tile.x < 0 or tile.x >= tile_count_x_f32;
        const tile_out_of_y_bounds = tile.y < 0 or tile.y >= tile_count_y_f32;
        if (tile_out_of_x_bounds or tile_out_of_y_bounds) return null;
        return tile;
    }

    pub fn tileToWorld(self: *const Map, tile: rl.Vector2) rl.Vector2 {
        const tile_dims = getTileDimensions();
        const tile_count_y_f32: f32 = @as(f32, @floatFromInt(self.tile_count_y));
        const y = (tile.x + tile.y) * tile_dims.y * 0.5;
        const x = (tile.x - tile.y + tile_count_y_f32) * tile_dims.x * 0.5;
        return rl.Vector2.init(x, y);
    }

    pub fn update(self: *Map, input_handler_ptr: *InputHandler, camera_ptr: *Camera) void {
        var hovered_tile: ?rl.Vector2 = null;
        if (rl.isCursorOnScreen()) hovered_tile = self.mousePosToMapTile(input_handler_ptr, camera_ptr.*.rl_camera);
        self.hovered_tile = hovered_tile;
    }
};
