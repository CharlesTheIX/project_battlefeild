const std = @import("std");
const MapData = @import("map_data.zig").MapData;
const AssetImage = @import("asset_image.zig").AssetImage;
const SpriteData = @import("sprite_data.zig").SpriteData;
const MapImageData = @import("map_image_data.zig").MapImageData;

pub const AssetData = enum {
    Invalid,
    // Maps
    Map1,
    // Sprites
    Sprite1,

    pub fn fromSlice(slice: []const u8) ?AssetImage {
        // Maps
        if (std.mem.eql(u8, slice, "map_1")) return .Map1;
        // Sprites
        if (std.mem.eql(u8, slice, "sprite_1")) return .Sprite1;
        return .Invalid;
    }

    pub fn toAsset(self: AssetData) ?[]const u8 {
        const embedded_assets = @import("embedded_assets");
        return switch (self) {
            // Maps
            .Map1 => embedded_assets.map_1_data,
            // Sprites
            .Sprite1 => embedded_assets.sprite_1_data,
            .Invalid => null,
        };
    }

    pub fn toMapData(self: AssetData) ?MapData {
        const asset_data = self.toAsset();
        if (asset_data) |slice| {
            return switch (self) {
                .Map1 => MapData.extractFromDataSlice(slice),
                else => null,
            };
        } else return null;
    }

    pub fn toMapImageData(self: AssetData) ?MapImageData {
        const asset_data = self.toAsset();
        if (asset_data) |slice| {
            return switch (self) {
                // Maps
                .Map1 => MapImageData.extractFromDataSlice(slice),
                else => null,
            };
        } else return null;
    }

    pub fn toSpriteData(self: AssetData) ?SpriteData {
        const asset_data = self.toAsset();
        if (asset_data) |slice| {
            return switch (self) {
                .Sprite1 => SpriteData.extractFromDataSlice(slice),
                else => null,
            };
        } else return null;
    }
};
