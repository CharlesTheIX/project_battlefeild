const std = @import("std");
const rl = @import("raylib");

pub const AssetData = enum {
    Placeholder,
    Invalid,

    pub fn fromSlice(slice: []const u8) ?AssetImage {
        if (std.mem.eql(u8, slice, "placeholder")) return .Placeholder;
        return .Invalid;
    }

    pub fn toAsset(self: *AssetData) ?[]const u8 {
        const embedded_assets = @import("embedded_assets");
        switch (self.*) {
            .Placeholder => return embedded_assets.placeholder_data,
            .Invalid => return null,
        }
    }
};

pub const AssetImage = enum {
    Placeholder,
    Invalid,

    pub fn fromSlice(slice: []const u8) ?AssetImage {
        if (std.mem.eql(u8, slice, "placeholder")) return .Placeholder;
        return .Invalid;
    }

    pub fn toAsset(self: *AssetData) ?[]const u8 {
        const embedded_assets = @import("embedded_assets");
        switch (self.*) {
            .Placeholder => return embedded_assets.placeholder_png,
            .Invalid => return null,
        }
    }

    pub fn toImage(self: AssetImage) ?rl.Image {
        const asset_data = self.toAsset();
        if (asset_data) |data| {
            return rl.loadImageFromMemory(.png, data, data.len) catch |err| {
                std.debug.print("Failed to load image from memory: {}\n", .{err});
                return null;
            };
        }
        return null;
    }

    pub fn toTexture(self: AssetImage) ?rl.Texture2D {
        const image = self.toImage();
        if (image) |img| {
            defer rl.unloadImage(img);
            return rl.loadTextureFromImage(img) catch |err| {
                std.debug.print("Failed to load texture from image: {}\n", .{err});
                return null;
            };
        }
        return null;
    }
};
