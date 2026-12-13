const rl = @import("raylib");
const Map = @import("root.zig").Map;
const MiniMap = @import("lib/mini_map.zig").MiniMap;
const MapType = @import("lib/map_type.zig").MapType;
const MapSelection = @import("lib/map_selection.zig").MapSelection;
const InputHandler = @import("../input_comps/input_handler.zig").InputHandler;
const getTileDimensions = @import("../utils.zig").getTileDimensions;

pub fn getMapCentre(map_ptr: *const Map) rl.Vector2 {
    const tile_count_x_f32 = @as(f32, @floatFromInt(map_ptr.*.tile_count_x));
    const tile_count_y_f32: f32 = @as(f32, @floatFromInt(map_ptr.*.tile_count_y));
    const tile = rl.Vector2.init(tile_count_x_f32, tile_count_y_f32).scale(0.5);
    return getMapTileToWorld(map_ptr, tile);
}

pub fn getMapRec(map_ptr: *const Map, opts: struct { buffer_tiles_x: u32 = 0, buffer_tiles_y: u32 = 0 }) rl.Rectangle {
    const tile_size = getTileDimensions(map_ptr.*.map_type);
    const tile_count_x_f32 = @as(f32, @floatFromInt(map_ptr.*.tile_count_x + opts.buffer_tiles_x));
    const tile_count_y_f32 = @as(f32, @floatFromInt(map_ptr.*.tile_count_y + opts.buffer_tiles_y));
    return switch (map_ptr.*.map_type) {
        .Orthographic => .init(0, 0, tile_count_x_f32 * tile_size.x, tile_count_y_f32 * tile_size.y),
        else => .init(0, 0, (tile_count_x_f32 + tile_count_y_f32) * tile_size.x * 0.5, (tile_count_x_f32 + tile_count_y_f32) * tile_size.y * 0.5),
    };
}

pub fn getMapTileToWorld(map_ptr: *const Map, tile: rl.Vector2) rl.Vector2 {
    const tile_size = getTileDimensions(map_ptr.*.map_type);
    switch (map_ptr.*.map_type) {
        .Orthographic => return rl.Vector2.init(tile.x * tile_size.x, tile.y * tile_size.y),
        else => {
            const tile_count_y_f32: f32 = @as(f32, @floatFromInt(map_ptr.*.tile_count_y));
            const y = (tile.x + tile.y) * tile_size.y * 0.5;
            const x = (tile.x - tile.y + tile_count_y_f32) * tile_size.x * 0.5;
            return rl.Vector2.init(x, y);
        },
    }
}

pub fn getMousePosToMapTile(map_ptr: *const Map, input_handler_ptr: *InputHandler, rl_camera: rl.Camera2D) ?rl.Vector2 {
    const tile_count_x_f32 = @as(f32, @floatFromInt(map_ptr.*.tile_count_x));
    const tile_count_y_f32 = @as(f32, @floatFromInt(map_ptr.*.tile_count_y));
    const world_pos = input_handler_ptr.*.mouse.getMouseWorldPos(rl_camera);
    const tile_pos = getWorldToMapTile(map_ptr, world_pos);
    const tile = rl.Vector2.init(@floor(tile_pos.x), @floor(tile_pos.y));
    const tile_out_of_x_bounds = tile.x < 0 or tile.x >= tile_count_x_f32;
    const tile_out_of_y_bounds = tile.y < 0 or tile.y >= tile_count_y_f32;
    if (tile_out_of_x_bounds or tile_out_of_y_bounds) return null;
    return tile;
}

pub fn getWorldToMapTile(map_ptr: *const Map, world_pos: rl.Vector2) rl.Vector2 {
    const tile_size = getTileDimensions(map_ptr.*.map_type);
    switch (map_ptr.*.map_type) {
        .Orthographic => return .init(world_pos.x / tile_size.x, world_pos.y / tile_size.y),
        else => {
            const y = world_pos.y / (tile_size.y * 0.5);
            const x = world_pos.x / (tile_size.x * 0.5) - @as(f32, @floatFromInt(map_ptr.*.tile_count_y));
            return .init((x + y) * 0.5, (y - x) * 0.5);
        },
    }
}

pub fn getMapSelectionClippedEndRectangle(start: rl.Vector2, end: rl.Vector2, blocked: rl.Rectangle) rl.Vector2 {
    if (blocked.width <= 0 or blocked.height <= 0) return end;
    const right = blocked.x + blocked.width;
    const bottom = blocked.y + blocked.height;
    if (@max(start.x, end.x) <= blocked.x or @min(start.x, end.x) >= right or @max(start.y, end.y) <= blocked.y or @min(start.y, end.y) >= bottom) return end;
    var result = end;
    var x_fraction: ?f32 = null;
    var y_fraction: ?f32 = null;
    if (start.x <= blocked.x and end.x > blocked.x) {
        x_fraction = (blocked.x - start.x) / (end.x - start.x);
    } else if (start.x >= right and end.x < right) x_fraction = (right - start.x) / (end.x - start.x);
    if (start.y <= blocked.y and end.y > blocked.y) {
        y_fraction = (blocked.y - start.y) / (end.y - start.y);
    } else if (start.y >= bottom and end.y < bottom) y_fraction = (bottom - start.y) / (end.y - start.y);
    if (x_fraction) |x| {
        if (y_fraction == null or x >= y_fraction.?) {
            result.x = if (start.x <= blocked.x) blocked.x else right;
            return result;
        }
    }
    if (y_fraction != null) result.y = if (start.y <= blocked.y) blocked.y else bottom;
    return result;
}

pub fn getMapSelectionScreenRec(map_selection_ptr: *const MapSelection, rl_camera: rl.Camera2D) ?rl.Rectangle {
    const start = rl.getWorldToScreen2D(map_selection_ptr.*.start orelse return null, rl_camera);
    return rl.Rectangle.init(@min(start.x, map_selection_ptr.*.end.x), @min(start.y, map_selection_ptr.*.end.y), @abs(start.x - map_selection_ptr.*.end.x), @abs(start.y - map_selection_ptr.*.end.y));
}

pub fn getMapSelectionTileEdgeDistance(point: rl.Vector2, edge: usize) f32 {
    return switch (edge) {
        0 => point.x,
        1 => 1.0 - point.x,
        2 => point.y,
        3 => 1.0 - point.y,
        else => unreachable,
    };
}

pub fn getMapSelectionTileIsSelected(tile: rl.Vector2, corners: [4]rl.Vector2, map_type: MapType) bool {
    var count: usize = corners.len;
    var polygon: [8]rl.Vector2 = undefined;
    for (corners, 0..) |corner, i| polygon[i] = corner.subtract(tile);
    for (0..4) |edge| {
        if (count < 3) return false;
        var clipped_count: usize = 0;
        var clipped: [8]rl.Vector2 = undefined;
        var previous = polygon[count - 1];
        var previous_distance = getMapSelectionTileEdgeDistance(previous, edge);
        for (polygon[0..count]) |current| {
            const distance = getMapSelectionTileEdgeDistance(current, edge);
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

pub fn getMapSelectionWorldRec(map_selection_ptr: *const MapSelection, rl_camera: rl.Camera2D) ?rl.Rectangle {
    const start = map_selection_ptr.*.start orelse return null;
    const end = rl.getScreenToWorld2D(map_selection_ptr.*.end, rl_camera);
    return rl.Rectangle.init(@min(start.x, end.x), @min(start.y, end.y), @abs(start.x - end.x), @abs(start.y - end.y));
}

pub fn getMiniMapViewportCorners(mini_map_ptr: *const MiniMap, screen: rl.Vector2, camera: rl.Camera2D) [4]rl.Vector2 {
    const screen_corners = [4]rl.Vector2{ .zero(), .init(screen.x, 0), screen, .init(0, screen.y) };
    var corners: [4]rl.Vector2 = undefined;
    for (screen_corners, 0..) |corner, i| {
        corners[i] = rl.getWorldToScreen2D(rl.getScreenToWorld2D(corner, camera), mini_map_ptr.*.rl_camera);
    }
    return corners;
}
