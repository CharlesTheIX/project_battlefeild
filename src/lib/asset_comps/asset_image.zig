const std = @import("std");
const rl = @import("raylib");

pub const AssetImage = enum {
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

    pub fn toAsset(self: AssetImage) ?[]const u8 {
        const embedded_assets = @import("embedded_assets");
        return switch (self) {
            .Invalid => null,
            // Maps
            .Map1 => embedded_assets.map_1_png,
            // Sprites
            .Sprite1 => embedded_assets.sprite_1_png,
        };
    }

    pub fn toImage(self: AssetImage) ?rl.Image {
        const asset_data = self.toAsset();
        if (asset_data) |data| {
            return rl.loadImageFromMemory(".png", data) catch |err| {
                std.debug.print("Failed to load image from memory: {}\n", .{err});
                return null;
            };
        } else return null;
    }

    pub fn toTexture(self: AssetImage) ?rl.Texture2D {
        const image = self.toImage();
        if (image) |img| {
            defer rl.unloadImage(img);
            return rl.loadTextureFromImage(img) catch |err| {
                std.debug.print("Failed to load texture from image: {}\n", .{err});
                return null;
            };
        } else return null;
    }
};
