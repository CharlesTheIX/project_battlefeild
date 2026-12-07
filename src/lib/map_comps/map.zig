const std = @import("std");
const rl = @import("raylib");
const Draw = @import("../draw.zig").Draw;
const Camera = @import("../camera.zig").Camera;
const Building = @import("buildings.zig").Building;
const AssetData = @import("../assets.zig").AssetData;
const BuildingType = @import("buildings.zig").BuildingType;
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
    building_preview: ?Building = null,
    building_preview_valid: bool = false,
    init_tile_focus: rl.Vector2 = .zero(),
    buildings: std.ArrayList(Building) = .empty,

    pub fn deinit(self: *Map) void {
        self.selection.deinit(self.allocator);
        self.buildings.deinit(self.allocator);
    }

    pub fn draw(self: *const Map) void {
        if (self.tile_count_x == 0 or self.tile_count_y == 0) return;
        self.drawBackground();
        for (self.buildings.items) |building| self.drawBuilding(building.tile(), building.dimensions(), rl.Color.violet.alpha(0.65));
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

    pub fn drawBuildingPreview(self: *const Map) void {
        const preview = self.building_preview orelse return;
        const tile = preview.tile();
        var size = preview.dimensions();
        const color = if (self.building_preview_valid) rl.Color.sky_blue.alpha(0.6) else rl.Color.red.alpha(0.6);
        size[0] = @min(size[0], self.tile_count_x - @as(u32, @intFromFloat(tile.x)));
        size[1] = @min(size[1], self.tile_count_y - @as(u32, @intFromFloat(tile.y)));
        self.drawBuilding(tile, size, color);
    }

    fn drawBuilding(self: *const Map, tile: rl.Vector2, dimensions: [2]u32, color: rl.Color) void {
        const size = rl.Vector2.init(@floatFromInt(dimensions[0]), @floatFromInt(dimensions[1]));
        var top = self.tileToWorld(tile);
        var bottom = self.tileToWorld(tile.add(size));
        var left = self.tileToWorld(tile.add(.init(0, size.y)));
        var right = self.tileToWorld(tile.add(.init(size.x, 0)));
        Draw.triangle(&top, &left, &bottom, color);
        Draw.triangle(&top, &bottom, &right, color);
        Draw.line(&top, &left, color, .{});
        Draw.line(&left, &bottom, color, .{});
        Draw.line(&bottom, &right, color, .{});
        Draw.line(&right, &top, color, .{});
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
            var start = self.tileToWorld(.init(offset_f32, 0));
            const tile_count_y_f32: f32 = @as(f32, @floatFromInt(self.tile_count_y));
            var end = self.tileToWorld(.init(offset_f32, tile_count_y_f32));
            Draw.line(&start, &end, color, .{});
            if (x == self.tile_count_x) break;
        }
        while (true) : (y += 1) {
            const offset_f32: f32 = @as(f32, @floatFromInt(y));
            var start = self.tileToWorld(.init(0, offset_f32));
            const tile_count_x_f32: f32 = @as(f32, @floatFromInt(self.tile_count_x));
            var end = self.tileToWorld(.init(tile_count_x_f32, offset_f32));
            Draw.line(&start, &end, color, .{});
            if (y == self.tile_count_y) break;
        }
    }

    fn drawTileHighlight(self: *const Map, tile: rl.Vector2, color: rl.Color) void {
        var top = self.tileToWorld(tile);
        var left = self.tileToWorld(tile.add(.init(0, 1)));
        var right = self.tileToWorld(tile.add(.init(1, 0)));
        var bottom = self.tileToWorld(tile.add(.init(1, 1)));
        Draw.triangle(&top, &left, &bottom, color);
        Draw.triangle(&top, &bottom, &right, color);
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
        self.buildings.clearRetainingCapacity();
        self.building_preview = null;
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

    pub fn update(self: *Map, input_handler_ptr: *InputHandler, camera_ptr: *Camera, blocked_recs: []const rl.Rectangle, mouse_blocked: bool, selected_building: ?BuildingType, building_rotated: bool) void {
        const active = rl.isWindowFocused() and rl.isCursorOnScreen();
        var hovered_tile: ?rl.Vector2 = null;
        if (active and !mouse_blocked) hovered_tile = self.mousePosToMapTile(input_handler_ptr, camera_ptr.*.rl_camera);
        self.hovered_tile = if (selected_building == null) hovered_tile else null;
        self.updateBuildingPlacement(selected_building, building_rotated, hovered_tile, rl.isMouseButtonPressed(.left));
        self.selection.update(
            self,
            input_handler_ptr.mouse.pos,
            camera_ptr.rl_camera,
            blocked_recs,
            mouse_blocked,
            active and selected_building == null,
            rl.isMouseButtonPressed(.left),
            rl.isMouseButtonDown(.left),
        );
    }

    fn updateBuildingPlacement(self: *Map, selected_building: ?BuildingType, building_rotated: bool, hovered_tile: ?rl.Vector2, place: bool) void {
        self.building_preview = null;
        self.building_preview_valid = false;
        if (selected_building) |building| {
            if (hovered_tile) |tile| {
                const footprint = Building.init(building, tile, building_rotated);
                self.building_preview = footprint;
                self.building_preview_valid = footprint.fits(self.tile_count_x, self.tile_count_y);
                if (self.building_preview_valid and place) {
                    self.buildings.append(self.allocator, footprint) catch @panic("Failed to store building");
                }
            }
        }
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
