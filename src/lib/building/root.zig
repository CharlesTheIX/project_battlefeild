const std = @import("std");
const rl = @import("raylib");

pub const _dev = @import("_dev.zig"); // DEV ONLY
pub const utils = @import("utils.zig");
pub const BuildingData = @import("lib/building_data.zig").BuildingData;
pub const BuildingType = @import("lib/building_type.zig").BuildingType;

pub const Building = union(BuildingType) {
    OneByOne: BuildingData,
    ThreeByThree: BuildingData,
    ThreeByFive: BuildingData,

    pub fn data(self: Building) BuildingData {
        return switch (self) {
            inline else => |value| value,
        };
    }

    pub fn deinit(self: Building) void {
        _ = self;
    }

    pub fn init(building_type: BuildingType, position: rl.Vector2, rotated: bool) Building {
        const building_data = BuildingData{ .tile = position, .rotated = rotated };
        return switch (building_type) {
            .OneByOne => .{ .OneByOne = building_data },
            .ThreeByThree => .{ .ThreeByThree = building_data },
            .ThreeByFive => .{ .ThreeByFive = building_data },
        };
    }
};
