const std = @import("std");
const rl = @import("raylib");
const Map = @import("map.zig").Map;
const Draw = @import("../draw.zig").Draw;
const MapType = @import("map_type.zig").MapType;

pub const MapSelection = struct {
    dragging: bool = false,
    start: ?rl.Vector2 = null,
    end: rl.Vector2 = .zero(),
    start_tile: ?rl.Vector2 = null,
    start_screen: rl.Vector2 = .zero(),
    preview: std.ArrayList(rl.Vector2) = .empty,
    selected_tiles: std.ArrayList(rl.Vector2) = .empty,

    pub fn clearData(self: *MapSelection) void {
        self.preview.clearRetainingCapacity();
        self.selected_tiles.clearRetainingCapacity();
    }

    fn clipEndToRectangle(start: rl.Vector2, end: rl.Vector2, blocked: rl.Rectangle) rl.Vector2 {
        if (blocked.width <= 0 or blocked.height <= 0) return end;
        const right = blocked.x + blocked.width;
        const bottom = blocked.y + blocked.height;
        if (@max(start.x, end.x) <= blocked.x or @min(start.x, end.x) >= right or @max(start.y, end.y) <= blocked.y or @min(start.y, end.y) >= bottom) return end;
        var result = end;
        var x_fraction: ?f32 = null;
        var y_fraction: ?f32 = null;
        if (start.x <= blocked.x and end.x > blocked.x) {
            x_fraction = (blocked.x - start.x) / (end.x - start.x);
        } else if (start.x >= right and end.x < right) {
            x_fraction = (right - start.x) / (end.x - start.x);
        }
        if (start.y <= blocked.y and end.y > blocked.y) {
            y_fraction = (blocked.y - start.y) / (end.y - start.y);
        } else if (start.y >= bottom and end.y < bottom) {
            y_fraction = (bottom - start.y) / (end.y - start.y);
        }
        if (x_fraction) |x| {
            if (y_fraction == null or x >= y_fraction.?) {
                result.x = if (start.x <= blocked.x) blocked.x else right;
                return result;
            }
        }
        if (y_fraction != null) result.y = if (start.y <= blocked.y) blocked.y else bottom;
        return result;
    }

    pub fn deinit(self: *MapSelection, allocator: std.mem.Allocator) void {
        self.preview.deinit(allocator);
        self.selected_tiles.deinit(allocator);
    }

    pub fn draw(self: *const MapSelection, rl_camera: rl.Camera2D) void {
        if (!self.dragging) return;
        const rec = self.getScreenSelectionRec(rl_camera) orelse return;
        Draw.rectangle(rec, .{ .color = rl.Color.orange.alpha(0.12), .has_border = true, .border_thickness = 4.0, .border_color = rl.Color.orange });
    }

    fn getScreenSelectionRec(self: *const MapSelection, rl_camera: rl.Camera2D) ?rl.Rectangle {
        const start = rl.getWorldToScreen2D(self.start orelse return null, rl_camera);
        return rl.Rectangle.init(@min(start.x, self.end.x), @min(start.y, self.end.y), @abs(start.x - self.end.x), @abs(start.y - self.end.y));
    }

    pub fn getWorldSelectionRec(self: *const MapSelection, rl_camera: rl.Camera2D) ?rl.Rectangle {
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

    pub fn update(
        self: *MapSelection,
        map: *const Map,
        mouse_pos: rl.Vector2,
        rl_camera: rl.Camera2D,
        blocked_recs: []const rl.Rectangle,
        mouse_blocked: bool,
        active: bool,
        pressed: bool,
        down: bool,
    ) void {
        if (!active) {
            self.start = null;
            self.dragging = false;
            self.preview.clearRetainingCapacity();
            return;
        }
        if (pressed and !mouse_blocked) {
            self.dragging = false;
            self.start_screen = mouse_pos;
            self.start_tile = map.hovered_tile;
            self.start = rl.getScreenToWorld2D(mouse_pos, rl_camera);
        }
        if (self.start == null) return;
        const start_screen = rl.getWorldToScreen2D(self.start.?, rl_camera);
        for (blocked_recs) |blocked_rec| {
            if (rl.checkCollisionPointRec(start_screen, blocked_rec)) {
                self.start = null;
                self.dragging = false;
                self.preview.clearRetainingCapacity();
                return;
            }
        }
        self.end = mouse_pos;
        for (blocked_recs) |blocked_rec| self.end = clipEndToRectangle(start_screen, self.end, blocked_rec);
        const delta = self.end.subtract(self.start_screen);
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
        const rec = self.getScreenSelectionRec(rl_camera) orelse return;
        if (rec.width == 0 or rec.height == 0) return;
        const screen_corners = [4]rl.Vector2{
            .init(rec.x, rec.y),
            .init(rec.x + rec.width, rec.y),
            .init(rec.x + rec.width, rec.y + rec.height),
            .init(rec.x, rec.y + rec.height),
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
};
