const std = @import("std");
const rl = @import("raylib");
const Camera = @import("camera.zig").Camera;
const MapType = @import("utils.zig").MapType;
const AssetData = @import("assets.zig").AssetData;
const InputHandler = @import("input_handler.zig").InputHandler;
const getTileDimensions = @import("utils.zig").getTileDimensions;

const MapSelection = struct {
    dragging: bool = false,
    start: ?rl.Vector2 = null,
    end: rl.Vector2 = .zero(),
    start_tile: ?rl.Vector2 = null,
    start_screen: rl.Vector2 = .zero(),
    preview: std.ArrayList(rl.Vector2) = .empty,
    selected_tiles: std.ArrayList(rl.Vector2) = .empty,

    pub fn deinit(self: *MapSelection, allocator: std.mem.Allocator) void {
        self.preview.deinit(allocator);
        self.selected_tiles.deinit(allocator);
    }

    pub fn draw(self: *const MapSelection, rl_camera: rl.Camera2D) void {
        if (!self.dragging) return;
        const rect = self.getScreenSelectionRect(rl_camera) orelse return;
        rl.drawRectangleRec(rect, rl.Color.orange.alpha(0.12));
        rl.drawRectangleLinesEx(rect, 4.0, rl.Color.orange);
    }

    fn getScreenSelectionRect(self: *const MapSelection, rl_camera: rl.Camera2D) ?rl.Rectangle {
        const start = rl.getWorldToScreen2D(self.start orelse return null, rl_camera);
        return rl.Rectangle.init(@min(start.x, self.end.x), @min(start.y, self.end.y), @abs(start.x - self.end.x), @abs(start.y - self.end.y));
    }

    pub fn getWorldSelectionRect(self: *const MapSelection, rl_camera: rl.Camera2D) ?rl.Rectangle {
        const start = self.start orelse return null;
        const end = rl.getScreenToWorld2D(self.end, rl_camera);
        return rl.Rectangle.init(@min(start.x, end.x), @min(start.y, end.y), @abs(start.x - end.x), @abs(start.y - end.y));
    }

    fn tileIsSelected(tile: rl.Vector2, corners: [4]rl.Vector2, map_type: MapType) bool {
        var count: usize = corners.len;
        var polygon: [8]rl.Vector2 = undefined;
        for (corners, 0..) |corner, i| polygon[i] = corner.subtract(tile);
        for (0..4) |edge| {
            if (count < 3) return false;
            var clipped_count: usize = 0;
            var clipped: [8]rl.Vector2 = undefined;
            var previous = polygon[count - 1];
            var previous_distance = tileEdgeDistance(previous, edge);
            for (polygon[0..count]) |current| {
                const distance = tileEdgeDistance(current, edge);
                if ((distance >= 0) != (previous_distance >= 0)) {
                    const t = previous_distance / (previous_distance - distance);
                    clipped[clipped_count] = previous.add(current.subtract(previous).scale(t));
                    clipped_count += 1;
                }
                if (distance >= 0) {
                    clipped[clipped_count] = current;
                    clipped_count += 1;
                }
                previous = current;
                previous_distance = distance;
            }
            polygon = clipped;
            count = clipped_count;
        }
        if (count < 3) return false;
        var twice_area: f32 = 0;
        for (polygon[0..count], 0..) |point, i| {
            const next = polygon[(i + 1) % count];
            twice_area += point.x * next.y - next.x * point.y;
        }
        // twice_area is double the fraction of the tile covered by the selection.
        return switch (map_type) {
            .Orthographic => @abs(twice_area) > 0.0001,
            else => @abs(twice_area) >= 1.0 - 0.0001,
        };
    }

    fn tileEdgeDistance(point: rl.Vector2, edge: usize) f32 {
        return switch (edge) {
            0 => point.x,
            1 => 1.0 - point.x,
            2 => point.y,
            3 => 1.0 - point.y,
            else => unreachable,
        };
    }

    pub fn update(self: *MapSelection, map: *const Map, mouse_pos: rl.Vector2, rl_camera: rl.Camera2D, active: bool, pressed: bool, down: bool) void {
        if (!active) {
            self.start = null;
            self.dragging = false;
            self.preview.clearRetainingCapacity();
            return;
        }
        if (pressed) {
            self.dragging = false;
            self.start_screen = mouse_pos;
            self.start_tile = map.hovered_tile;
            self.start = rl.getScreenToWorld2D(mouse_pos, rl_camera);
        }
        if (self.start == null) return;

        self.end = mouse_pos;
        const delta = mouse_pos.subtract(self.start_screen);
        if (delta.x * delta.x + delta.y * delta.y >= 16) self.dragging = true;
        if (self.dragging) self.updatePreview(map, rl_camera);

        if (!down) {
            if (self.dragging) {
                std.mem.swap(std.ArrayList(rl.Vector2), &self.selected_tiles, &self.preview);
            } else {
                self.selected_tiles.clearRetainingCapacity();
                if (self.start_tile) |tile| {
                    self.selected_tiles.append(map.allocator, tile) catch @panic("Failed to store tile selection");
                }
            }
            self.start = null;
            self.dragging = false;
            self.preview.clearRetainingCapacity();
        }
    }

    fn updatePreview(self: *MapSelection, map: *const Map, rl_camera: rl.Camera2D) void {
        self.preview.clearRetainingCapacity();
        const rect = self.getScreenSelectionRect(rl_camera) orelse return;
        if (rect.width == 0 or rect.height == 0) return;
        const screen_corners = [4]rl.Vector2{
            .init(rect.x, rect.y),
            .init(rect.x + rect.width, rect.y),
            .init(rect.x + rect.width, rect.y + rect.height),
            .init(rect.x, rect.y + rect.height),
        };

        var max = rl.Vector2.zero();
        var corners: [4]rl.Vector2 = undefined;
        var min = rl.Vector2.init(@floatFromInt(map.tile_count_x), @floatFromInt(map.tile_count_y));
        for (screen_corners, 0..) |corner, i| {
            corners[i] = map.worldToTile(rl.getScreenToWorld2D(corner, rl_camera));
            min.x = @min(min.x, corners[i].x);
            min.y = @min(min.y, corners[i].y);
            max.x = @max(max.x, corners[i].x);
            max.y = @max(max.y, corners[i].y);
        }
        const start_x: u32 = @intFromFloat(@max(0, @floor(min.x)));
        const start_y: u32 = @intFromFloat(@max(0, @floor(min.y)));
        const end_x: u32 = @intFromFloat(@min(@as(f32, @floatFromInt(map.tile_count_x)), @max(0, @ceil(max.x))));
        const end_y: u32 = @intFromFloat(@min(@as(f32, @floatFromInt(map.tile_count_y)), @max(0, @ceil(max.y))));
        var x = start_x;
        while (x < end_x) : (x += 1) {
            var y = start_y;
            while (y < end_y) : (y += 1) {
                const tile = rl.Vector2.init(@floatFromInt(x), @floatFromInt(y));
                if (tileIsSelected(tile, corners, map.map_type)) self.preview.append(map.allocator, tile) catch @panic("Failed to store tile selection");
            }
        }
    }

    pub fn clearData(self: *MapSelection) void {
        self.preview.clearRetainingCapacity();
        self.selected_tiles.clearRetainingCapacity();
    }
};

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
        rl.drawRectanglePro(self.getMapRect(.{}), .zero(), 0.0, rl.Color.white.alpha(0.3));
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

    pub fn getMapRect(self: *const Map, opts: struct { buffer_tiles_x: u32 = 0, buffer_tiles_y: u32 = 0 }) rl.Rectangle {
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

    pub fn update(self: *Map, input_handler_ptr: *InputHandler, camera_ptr: *Camera) void {
        var hovered_tile: ?rl.Vector2 = null;
        if (rl.isCursorOnScreen()) hovered_tile = self.mousePosToMapTile(input_handler_ptr, camera_ptr.*.rl_camera);
        self.hovered_tile = hovered_tile;
        self.selection.update(
            self,
            input_handler_ptr.mouse.pos,
            camera_ptr.rl_camera,
            rl.isWindowFocused() and rl.isCursorOnScreen(),
            rl.isMouseButtonPressed(.left),
            rl.isMouseButtonDown(.left),
        );
    }

    fn worldToTile(self: *const Map, world_pos: rl.Vector2) rl.Vector2 {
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
