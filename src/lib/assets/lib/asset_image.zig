const std = @import("std");
const rl = @import("raylib");

pub const AssetImage = enum {
    Invalid,
    // Maps
    Map1,
    // Sprites
    Gengar,
    Pikachu,
    Snorelax,
    Smeargle,
    Squirtle,

    pub fn arr() []const AssetImage {
        return &[_]AssetImage{ .Map1, .Gengar, .Pikachu, .Snorelax, .Smeargle, .Squirtle };
    }

    pub fn fromSlice(slice: []const u8) ?AssetImage {
        // Maps
        if (std.mem.eql(u8, slice, "map_1")) return .Map1;
        // Sprites
        if (std.mem.eql(u8, slice, "gengar")) return .Gengar;
        if (std.mem.eql(u8, slice, "pikachu")) return .Pikachu;
        if (std.mem.eql(u8, slice, "snorelax")) return .Snorelax;
        if (std.mem.eql(u8, slice, "smeargle")) return .Smeargle;
        if (std.mem.eql(u8, slice, "squirtle")) return .Squirtle;
        return .Invalid;
    }

    pub fn toAsset(self: AssetImage) ?[]const u8 {
        const embedded_assets = @import("embedded_assets");
        return switch (self) {
            .Invalid => null,
            // Maps
            .Map1 => embedded_assets.map_1_png,
            // Sprites
            .Gengar => embedded_assets.gengar_png,
            .Pikachu => embedded_assets.pikachu_png,
            .Snorelax => embedded_assets.snorelax_png,
            .Smeargle => embedded_assets.smeargle_png,
            .Squirtle => embedded_assets.squirtle_png,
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

    pub fn toSlice(self: AssetImage) []const u8 {
        return switch (self) {
            .Invalid => "invalid",
            // Maps
            .Map1 => "map_1",
            // Sprites
            .Gengar => "gengar",
            .Pikachu => "pikachu",
            .Snorelax => "snorelax",
            .Smeargle => "smeargle",
            .Squirtle => "squirtle",
        };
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
