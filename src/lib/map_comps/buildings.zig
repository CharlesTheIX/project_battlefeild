const std = @import("std");
const rl = @import("raylib");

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

const BuildingData = struct {
    rotated: bool,
    tile: rl.Vector2,
};

pub const BuildingType = enum {
    OneByOne,
    ThreeByThree,
    ThreeByFive,

    pub const options = [_]BuildingType{ .OneByOne, .ThreeByThree, .ThreeByFive };

    pub fn label(self: BuildingType) []const u8 {
        return switch (self) {
            .OneByOne => "1x1",
            .ThreeByThree => "3x3",
            .ThreeByFive => "3x5",
        };
    }

    pub fn dimensions(self: BuildingType, rotated: bool) [2]u32 {
        const size: [2]u32 = switch (self) {
            .OneByOne => .{ 1, 1 },
            .ThreeByThree => .{ 3, 3 },
            .ThreeByFive => .{ 3, 5 },
        };
        return if (rotated) .{ size[1], size[0] } else size;
    }
};
