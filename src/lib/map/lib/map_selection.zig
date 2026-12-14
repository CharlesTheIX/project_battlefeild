const std = @import("std");
const rl = @import("raylib");
const utils = @import("../utils.zig");
const Map = @import("../root.zig").Map;
const MapType = @import("map_type.zig").MapType;
const drawRectangle = @import("../../draw/root.zig").drawRectangle;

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

    pub fn deinit(self: *MapSelection, allocator: std.mem.Allocator) void {
        self.preview.deinit(allocator);
        self.selected_tiles.deinit(allocator);
    }

    pub fn draw(self: *const MapSelection, rl_camera: rl.Camera2D) void {
        if (!self.dragging) return;
        const rec = utils.getMapSelectionScreenRec(self, rl_camera) orelse return;
        drawRectangle(rec, .{ .color = rl.Color.orange.alpha(0.12), .has_border = true, .border_thickness = 4.0, .border_color = rl.Color.orange });
    }

    pub fn update(self: *MapSelection, map: *const Map, mouse_pos: rl.Vector2, rl_camera: rl.Camera2D, blocked_recs: []const rl.Rectangle, mouse_blocked: bool, active: bool, pressed: bool, down: bool) void {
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
        for (blocked_recs) |blocked_rec| self.end = utils.getMapSelectionClippedEndRectangle(start_screen, self.end, blocked_rec);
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
                if (utils.getMapSelectionTileIsSelected(tile, corners, map.map_type)) self.preview.append(map.allocator, tile) catch @panic("Failed to store tile selection");
            }
        }
    }
};
