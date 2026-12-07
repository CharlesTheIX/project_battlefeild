const std = @import("std");
const rl = @import("raylib");
const Draw = @import("../draw.zig").Draw;
const Camera = @import("../camera.zig").Camera;
const AssetData = @import("../assets.zig").AssetData;
const MapSelection = @import("map_selection.zig").MapSelection;
const InputHandler = @import("../input_comps/input_handler.zig").InputHandler;
const getTileDimensions = @import("../utils.zig").getTileDimensions;

pub const Map = struct {
    tile_count_x: u32 = 0,
    tile_count_y: u32 = 0,
    allocator: std.mem.Allocator,
    selection: MapSelection = .{},
    map_type: MapType = .Isometric,
    hovered_tile: ?rl.Vector2 = null,
    init_tile_focus: rl.Vector2 = .zero(),

    pub fn deinit(self: *Map) void {
        self.selection.deinit(self.allocator);
    }

    pub fn draw(self: *const Map) void {
        if (self.tile_count_x == 0 or self.tile_count_y == 0) return;
        self.drawBackground();
        const tiles = if (self.selection.dragging) self.selection.preview.items else self.selection.selected_tiles.items;
        for (tiles) |tile| self.drawTileHighlight(tile, rl.Color.orange.alpha(0.5));
        if (!self.selection.dragging) {
            if (self.hovered_tile) |tile| {
                var selected = false;
                for (tiles) |selected_tile| {
                    if (tile.x == selected_tile.x and tile.y == selected_tile.y) {
                        selected = true;
                        break;
                    }
                }
                if (!selected) self.drawHoveredTile();
            }
        }
        self.drawTileGrid();
    }

    fn drawBackground(self: *const Map) void {
        Draw.rectangle(self.getMapRec(.{}), .{ .color = rl.Color.white.alpha(0.3) });
    }

    fn drawHoveredTile(self: *const Map) void {
        if (self.hovered_tile) |tile| self.drawTileHighlight(tile, rl.Color.orange.alpha(0.3));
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

    fn drawTileHighlight(self: *const Map, tile: rl.Vector2, color: rl.Color) void {
        const top = self.tileToWorld(tile);
        const left = self.tileToWorld(tile.add(.init(0, 1)));
        const right = self.tileToWorld(tile.add(.init(1, 0)));
        const bottom = self.tileToWorld(tile.add(.init(1, 1)));
        rl.drawTriangle(top, left, bottom, color);
        rl.drawTriangle(top, bottom, right, color);
    }

    pub fn getMapRec(self: *const Map, opts: struct { buffer_tiles_x: u32 = 0, buffer_tiles_y: u32 = 0 }) rl.Rectangle {
        const tile_size = getTileDimensions(self.map_type);
        const tile_count_x_f32 = @as(f32, @floatFromInt(self.tile_count_x + opts.buffer_tiles_x));
        const tile_count_y_f32 = @as(f32, @floatFromInt(self.tile_count_y + opts.buffer_tiles_y));
        return switch (self.map_type) {
            .Orthographic => .init(0, 0, tile_count_x_f32 * tile_size.x, tile_count_y_f32 * tile_size.y),
            else => .init(0, 0, (tile_count_x_f32 + tile_count_y_f32) * tile_size.x * 0.5, (tile_count_x_f32 + tile_count_y_f32) * tile_size.y * 0.5),
        };
    }

    pub fn getMapCentre(self: *const Map) rl.Vector2 {
        const tile_count_x_f32 = @as(f32, @floatFromInt(self.tile_count_x));
        const tile_count_y_f32: f32 = @as(f32, @floatFromInt(self.tile_count_y));
        return self.tileToWorld(.init(tile_count_x_f32 * 0.5, tile_count_y_f32 * 0.5));
    }

    pub fn init(allocator: std.mem.Allocator, asset_data: AssetData) Map {
        const map_data = asset_data.toMapData();
        if (map_data) |d| return Map{ .allocator = allocator, .tile_count_x = d.tile_count_x, .tile_count_y = d.tile_count_y, .init_tile_focus = d.init_tile_focus, .map_type = d.map_type };
        return Map{ .allocator = allocator };
    }

    pub fn load(self: *Map, asset_data: AssetData) void {
        self.selection.clearData();
        const map_data = asset_data.toMapData();
        if (map_data) |d| {
            self.tile_count_x = d.tile_count_x;
            self.tile_count_y = d.tile_count_y;
            self.init_tile_focus = d.init_tile_focus;
            self.map_type = d.map_type;
        }
    }

    fn mousePosToMapTile(self: *const Map, input_handler_ptr: *InputHandler, rl_camera: rl.Camera2D) ?rl.Vector2 {
        const tile_count_x_f32 = @as(f32, @floatFromInt(self.tile_count_x));
        const tile_count_y_f32 = @as(f32, @floatFromInt(self.tile_count_y));
        const world_pos = input_handler_ptr.*.mouse.getMouseWorldPos(rl_camera);
        const tile_pos = self.worldToTile(world_pos);
        const tile = rl.Vector2.init(@floor(tile_pos.x), @floor(tile_pos.y));
        const tile_out_of_x_bounds = tile.x < 0 or tile.x >= tile_count_x_f32;
        const tile_out_of_y_bounds = tile.y < 0 or tile.y >= tile_count_y_f32;
        if (tile_out_of_x_bounds or tile_out_of_y_bounds) return null;
        return tile;
    }

    pub fn tileToWorld(self: *const Map, tile: rl.Vector2) rl.Vector2 {
        const tile_size = getTileDimensions(self.map_type);
        switch (self.map_type) {
            .Orthographic => return rl.Vector2.init(tile.x * tile_size.x, tile.y * tile_size.y),
            else => {
                const tile_count_y_f32: f32 = @as(f32, @floatFromInt(self.tile_count_y));
                const y = (tile.x + tile.y) * tile_size.y * 0.5;
                const x = (tile.x - tile.y + tile_count_y_f32) * tile_size.x * 0.5;
                return rl.Vector2.init(x, y);
            },
        }
    }

    pub fn update(self: *Map, input_handler_ptr: *InputHandler, camera_ptr: *Camera, blocked_recs: []const rl.Rectangle, mouse_blocked: bool) void {
        var hovered_tile: ?rl.Vector2 = null;
        if (rl.isCursorOnScreen() and !mouse_blocked) hovered_tile = self.mousePosToMapTile(input_handler_ptr, camera_ptr.*.rl_camera);
        self.hovered_tile = hovered_tile;
        self.selection.update(
            self,
            input_handler_ptr.mouse.pos,
            camera_ptr.rl_camera,
            blocked_recs,
            mouse_blocked,
            rl.isWindowFocused() and rl.isCursorOnScreen(),
            rl.isMouseButtonPressed(.left),
            rl.isMouseButtonDown(.left),
        );
    }

    pub fn worldToTile(self: *const Map, world_pos: rl.Vector2) rl.Vector2 {
        const tile_size = getTileDimensions(self.map_type);
        switch (self.map_type) {
            .Orthographic => return .init(world_pos.x / tile_size.x, world_pos.y / tile_size.y),
            else => {
                const y = world_pos.y / (tile_size.y * 0.5);
                const x = world_pos.x / (tile_size.x * 0.5) - @as(f32, @floatFromInt(self.tile_count_y));
                return .init((x + y) * 0.5, (y - x) * 0.5);
            },
        }
    }
};

pub const MapType = enum {
    Invalid,
    Isometric,
    Orthographic,
    pub fn fromSlice(slice: []const u8) MapType {
        if (std.mem.eql(u8, slice, "isometric")) return .Isometric;
        if (std.mem.eql(u8, slice, "orthographic")) return .Orthographic;
        return .Invalid;
    }
    pub fn toSlice(self: MapType, opts: struct { case: enum { Upper, Lower } = .Upper }) []const u8 {
        const c = opts.case;
        return switch (self) {
            .Isometric => if (c == .Upper) "Isometric" else "isometric",
            .Orthographic => if (c == .Upper) "Orthographic" else "orthographic",
            .Invalid => if (c == .Upper) "Invalid" else "invalid",
        };
    }
};
