const std = @import("std");
const MapData = @import("map_data.zig").MapData;
const ImageData = @import("image_data.zig").ImageData;
const AssetImage = @import("asset_image.zig").AssetImage;

pub const AssetData = enum {
    Map1,
    Invalid,

    pub fn fromSlice(slice: []const u8) ?AssetImage {
        if (std.mem.eql(u8, slice, "map_1")) return .Map1;
        return .Invalid;
    }

    pub fn toAsset(self: AssetData) ?[]const u8 {
        const embedded_assets = @import("embedded_assets");
        switch (self) {
            .Map1 => return embedded_assets.map_1_data,
            .Invalid => return null,
        }
    }

    pub fn toImageData(self: AssetData) ?ImageData {
        const asset_data = self.toAsset();
        if (asset_data) |slice| {
            switch (self) {
                .Map1 => return ImageData.extractFromDataSlice(slice),
                .Invalid => return null,
            }
        }
        return null;
    }

    pub fn toMapData(self: AssetData) ?MapData {
        const asset_data = self.toAsset();
        if (asset_data) |slice| {
            switch (self) {
                .Map1 => return MapData.extractFromDataSlice(slice),
                .Invalid => return null,
            }
        }
        return null;
    }
};
