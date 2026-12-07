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
