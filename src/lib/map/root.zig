const std = @import("std");
const rl = @import("raylib");
const Camera = @import("../camera/root.zig").Camera;
const AssetData = @import("../assets/root.zig").AssetData;
const InputHandler = @import("../input_handler/root.zig").InputHandler;
const getTileDimensions = @import("../utils.zig").getTileDimensions;
const drawLine = @import("../draw/root.zig").drawLine;
const drawRectangle = @import("../draw/root.zig").drawRectangle;
const drawTriangle = @import("../draw/root.zig").drawTriangle;

const Building = @import("../building_comps/building.zig").Building;
const BuildingType = @import("../building_comps/building_type.zig").BuildingType;

pub const _dev = @import("_dev.zig"); // DEV ONLY
pub const utils = @import("utils.zig");
pub const MiniMap = @import("lib/mini_map.zig").MiniMap;
pub const MapData = @import("lib/map_data.zig").MapData;
pub const MapType = @import("lib/map_type.zig").MapType;
pub const MapSelection = @import("lib/map_selection.zig").MapSelection;
pub const MapImageData = @import("lib/map_image_data.zig").MapImageData;
pub const MiniMapPlacement = @import("lib/mini_map_placement.zig").MiniMapPlacement;

pub const Map = struct {
    tile_count_x: u32 = 0,
    tile_count_y: u32 = 0,
    allocator: std.mem.Allocator,
    selection: MapSelection = .{},
    map_name: []const u8 = "map_1",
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

    fn drawBackground(self: *const Map) void {
        drawRectangle(self.getMapRec(.{}), .{ .color = rl.Color.black });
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
        drawTriangle(&top, &left, &bottom, .{ .color = color });
        drawTriangle(&top, &bottom, &right, .{ .color = color });
        drawLine(&top, &left, .{ .color = color });
        drawLine(&left, &bottom, .{ .color = color });
        drawLine(&bottom, &right, .{ .color = color });
        drawLine(&right, &top, .{ .color = color });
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
            drawLine(&start, &end, .{ .color = color });
            if (x == self.tile_count_x) break;
        }
        while (true) : (y += 1) {
            const offset_f32: f32 = @as(f32, @floatFromInt(y));
            var start = self.tileToWorld(.init(0, offset_f32));
            const tile_count_x_f32: f32 = @as(f32, @floatFromInt(self.tile_count_x));
            var end = self.tileToWorld(.init(tile_count_x_f32, offset_f32));
            drawLine(&start, &end, .{ .color = color });
            if (y == self.tile_count_y) break;
        }
    }

    pub fn drawTileHighlight(self: *const Map, tile: rl.Vector2, color: rl.Color) void {
        var top = self.tileToWorld(tile);
        var left = self.tileToWorld(tile.add(.init(0, 1)));
        var right = self.tileToWorld(tile.add(.init(1, 0)));
        var bottom = self.tileToWorld(tile.add(.init(1, 1)));
        drawTriangle(&top, &left, &bottom, .{ .color = color });
        drawTriangle(&top, &bottom, &right, .{ .color = color });
    }

    pub fn init(allocator: std.mem.Allocator, map_name: []const u8) Map {
        const map_data = AssetData.fromSlice(map_name).toMapData();
        if (map_data) |d| return Map{ .allocator = allocator, .tile_count_x = d.tile_count_x, .tile_count_y = d.tile_count_y, .init_tile_focus = d.init_tile_focus, .map_type = d.map_type, .map_name = map_name };
        return Map{
            .allocator = allocator,
        };
    }

    pub fn load(self: *Map, map_name: []const u8) void {
        self.selection.clearData();
        self.buildings.clearRetainingCapacity();
        self.building_preview = null;
        const map_data = AssetData.fromSlice(map_name).toMapData();
        if (map_data) |d| {
            self.tile_count_x = d.tile_count_x;
            self.tile_count_y = d.tile_count_y;
            self.init_tile_focus = d.init_tile_focus;
            self.map_type = d.map_type;
        }
    }

    pub fn update(self: *Map, input_handler_ptr: *InputHandler, camera_ptr: *Camera, blocked_recs: []const rl.Rectangle, mouse_blocked: bool, selected_building: ?BuildingType, building_rotated: bool, player_selected: bool) void {
        const active = rl.isWindowFocused() and rl.isCursorOnScreen();
        var hovered_tile: ?rl.Vector2 = null;
        if (active and !mouse_blocked) hovered_tile = self.mousePosToMapTile(input_handler_ptr, camera_ptr.*.rl_camera);
        self.hovered_tile = if (selected_building == null and !player_selected) hovered_tile else null;
        self.updateBuildingPlacement(selected_building, building_rotated, hovered_tile, rl.isMouseButtonPressed(.left));
        self.selection.update(
            self,
            input_handler_ptr.mouse.pos,
            camera_ptr.rl_camera,
            blocked_recs,
            mouse_blocked,
            active and selected_building == null and !player_selected,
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
                if (self.building_preview_valid) {
                    for (self.buildings.items) |existing| {
                        if (footprint.overlaps(existing)) {
                            self.building_preview_valid = false;
                            break;
                        }
                    }
                }
                if (self.building_preview_valid and place) {
                    self.buildings.append(self.allocator, footprint) catch @panic("Failed to store building");
                    self.building_preview_valid = false;
                }
            }
        }
    }
};
