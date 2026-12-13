const std = @import("std");
const MapData = @import("../../map/root.zig").MapData;
const AssetImage = @import("asset_image.zig").AssetImage;
const SpriteData = @import("../../sprite/root.zig").SpriteData;
const MapImageData = @import("../../map/root.zig").MapImageData;

pub const AssetData = enum {
    Invalid,
    // Maps
    Map1,
    // Sprites
    Gengar,
    Pikachu,
    Snorelax,
    Smeargle,
    Squirtle,

    pub fn arr() []const AssetData {
        return &[_]AssetData{ .Map1, .Gengar, .Pikachu, .Snorelax, .Smeargle, .Squirtle };
    }

    pub fn fromSlice(slice: []const u8) AssetData {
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

    pub fn toAsset(self: AssetData) ?[]const u8 {
        const embedded_assets = @import("embedded_assets");
        return switch (self) {
            .Invalid => null,
            // Maps
            .Map1 => embedded_assets.map_1_data,
            // Sprites
            .Gengar => embedded_assets.gengar_data,
            .Pikachu => embedded_assets.pikachu_data,
            .Snorelax => embedded_assets.snorelax_data,
            .Smeargle => embedded_assets.smeargle_data,
            .Squirtle => embedded_assets.squirtle_data,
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

    pub fn toSlice(self: AssetData, opts: struct { case: enum { Upper, Lower } = .Upper }) []const u8 {
        const c = opts.case;
        return switch (self) {
            .Invalid => if (c == .Upper) "INVALID" else "invalid",
            // Maps
            .Map1 => if (c == .Upper) "MAP 1" else "map 1",
            // Sprites
            .Gengar => if (c == .Upper) "GENGAR" else "gengar",
            .Pikachu => if (c == .Upper) "PIKACHU" else "pikachu",
            .Snorelax => if (c == .Upper) "SNORELAX" else "snorelax",
            .Smeargle => if (c == .Upper) "SMEARGLE" else "smeargle",
            .Squirtle => if (c == .Upper) "SQUIRTLE" else "squirtle",
        };
    }

    pub fn toSpriteData(self: AssetData) ?SpriteData {
        const asset_data = self.toAsset();
        if (asset_data) |slice| {
            return switch (self) {
                .Gengar => SpriteData.extractFromDataSlice(slice),
                .Pikachu => SpriteData.extractFromDataSlice(slice),
                .Snorelax => SpriteData.extractFromDataSlice(slice),
                .Smeargle => SpriteData.extractFromDataSlice(slice),
                .Squirtle => SpriteData.extractFromDataSlice(slice),
                else => null,
            };
        } else return null;
    }
};
