const std = @import("std");
const rl = @import("raylib");
const Building = @import("root.zig").Building;

pub fn getBuildingDimensions(building_ptr: *Building) [2]u32 {
    return std.meta.activeTag(building_ptr.*).dimensions(building_ptr.*.data().rotated);
}

pub fn getBuildingFitsInMap(building_ptr: *Building, map_tile_count_x: u32, map_tile_count_y: u32) bool {
    const size = getBuildingDimensions(building_ptr);
    const position = getBuildingTile(building_ptr);
    const position_greater_than_zero = position.x >= 0 and position.y >= 0;
    const position_within_x_bounds = position.x + @as(f32, @floatFromInt(size[0])) <= @as(f32, @floatFromInt(map_tile_count_x));
    const position_within_y_bounds = position.y + @as(f32, @floatFromInt(size[1])) <= @as(f32, @floatFromInt(map_tile_count_y));
    return position_greater_than_zero and position_within_x_bounds and position_within_y_bounds;
}

pub fn getBuildingOverlapsOtherBuildings(building_ptr: *Building, other_building_ptr: *Building) bool {
    const size = getBuildingDimensions(building_ptr);
    const position = getBuildingTile(building_ptr);
    const other_size = getBuildingDimensions(other_building_ptr);
    const other_position = getBuildingTile(other_building_ptr);
    return position.x < other_position.x + @as(f32, @floatFromInt(other_size[0])) and
        position.x + @as(f32, @floatFromInt(size[0])) > other_position.x and
        position.y < other_position.y + @as(f32, @floatFromInt(other_size[1])) and
        position.y + @as(f32, @floatFromInt(size[1])) > other_position.y;
}

pub fn getBuildingTile(building_ptr: *Building) rl.Vector2 {
    return building_ptr.*.data().tile;
}
