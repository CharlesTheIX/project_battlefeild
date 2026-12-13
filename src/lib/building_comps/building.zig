const std = @import("std");
const rl = @import("raylib");

const BuildingData = @import("building_data.zig").BuildingData;
const BuildingType = @import("building_type.zig").BuildingType;

pub const Building = union(BuildingType) {
    OneByOne: BuildingData,
    ThreeByThree: BuildingData,
    ThreeByFive: BuildingData,

    fn data(self: Building) BuildingData {
        return switch (self) {
            inline else => |value| value,
        };
    }

    pub fn deinit(self: Building) void {
        _ = self;
    }

    pub fn dimensions(self: Building) [2]u32 {
        return std.meta.activeTag(self).dimensions(self.data().rotated);
    }

    pub fn fits(self: Building, count_x: u32, count_y: u32) bool {
        const position = self.tile();
        const size = self.dimensions();
        const position_greater_than_zero = position.x >= 0 and position.y >= 0;
        const position_within_x_bounds = position.x + @as(f32, @floatFromInt(size[0])) <= @as(f32, @floatFromInt(count_x));
        const position_within_y_bounds = position.y + @as(f32, @floatFromInt(size[1])) <= @as(f32, @floatFromInt(count_y));
        return position_greater_than_zero and position_within_x_bounds and position_within_y_bounds;
    }

    pub fn overlaps(self: Building, other: Building) bool {
        const position = self.tile();
        const size = self.dimensions();
        const other_position = other.tile();
        const other_size = other.dimensions();
        return position.x < other_position.x + @as(f32, @floatFromInt(other_size[0])) and
            position.x + @as(f32, @floatFromInt(size[0])) > other_position.x and
            position.y < other_position.y + @as(f32, @floatFromInt(other_size[1])) and
            position.y + @as(f32, @floatFromInt(size[1])) > other_position.y;
    }

    pub fn init(building_type: BuildingType, position: rl.Vector2, rotated: bool) Building {
        const building_data = BuildingData{ .tile = position, .rotated = rotated };
        return switch (building_type) {
            .OneByOne => .{ .OneByOne = building_data },
            .ThreeByThree => .{ .ThreeByThree = building_data },
            .ThreeByFive => .{ .ThreeByFive = building_data },
        };
    }

    pub fn tile(self: Building) rl.Vector2 {
        return self.data().tile;
    }
};
