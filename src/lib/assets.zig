const std = @import("std");
const rl = @import("raylib");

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

pub const AssetImage = enum {
    Map1,
    Invalid,

    pub fn fromSlice(slice: []const u8) ?AssetImage {
        if (std.mem.eql(u8, slice, "map_1")) return .Placeholder;
        return .Invalid;
    }

    pub fn toAsset(self: AssetImage) ?[]const u8 {
        const embedded_assets = @import("embedded_assets");
        switch (self) {
            .Map1 => return embedded_assets.map_1_png,
            .Invalid => return null,
        }
    }

    pub fn toImage(self: AssetImage) ?rl.Image {
        const asset_data = self.toAsset();
        if (asset_data) |data| {
            return rl.loadImageFromMemory(".png", data) catch |err| {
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

const ImageData = struct {
    width: u32,
    height: u32,

    pub fn extractFromDataSlice(slice: []const u8) ?ImageData {
        var width: ?u32 = null;
        var height: ?u32 = null;
        var image_data: ImageData = .{ .width = 0, .height = 0 };
        var slice_it = std.mem.splitSequence(u8, slice, "\n");
        while (slice_it.next()) |line| {
            var key_value = std.mem.splitSequence(u8, line, "=");
            const key = key_value.next() orelse continue;
            const value = key_value.next() orelse continue;
            if (std.mem.eql(u8, key, "width")) width = std.fmt.parseInt(u32, value, 10) catch continue;
            if (std.mem.eql(u8, key, "height")) height = std.fmt.parseInt(u32, value, 10) catch continue;
        }
        if (width) |w| {
            image_data.width = w;
        } else return null;
        if (height) |h| {
            image_data.height = h;
        } else return null;
        return image_data;
    }
};

const MapData = struct {
    width: u32,
    height: u32,
    init_tile_focus: rl.Vector2,

    pub fn extractFromDataSlice(slice: []const u8) ?MapData {
        var width: ?u32 = null;
        var height: ?u32 = null;
        var init_tile_focus: ?rl.Vector2 = null;
        var map_data: MapData = .{ .width = 0, .height = 0, .init_tile_focus = .init(0, 0) };
        var slice_it = std.mem.splitSequence(u8, slice, "\n");
        while (slice_it.next()) |line| {
            var key_value = std.mem.splitSequence(u8, line, "=");
            const key = key_value.next() orelse continue;
            const value = key_value.next() orelse continue;
            if (std.mem.eql(u8, key, "width")) width = std.fmt.parseInt(u32, value, 10) catch continue;
            if (std.mem.eql(u8, key, "height")) height = std.fmt.parseInt(u32, value, 10) catch continue;
            if (std.mem.eql(u8, key, "init_tile_focus")) {
                var coords_it = std.mem.splitSequence(u8, value, ",");
                const x = coords_it.next() orelse continue;
                const y = coords_it.next() orelse continue;
                const fx = std.fmt.parseFloat(f32, x) catch continue;
                const fy = std.fmt.parseFloat(f32, y) catch continue;
                init_tile_focus = rl.Vector2{ .x = fx, .y = fy };
            }
        }
        if (width) |w| {
            map_data.width = w;
        } else return null;
        if (height) |h| {
            map_data.height = h;
        } else return null;
        if (init_tile_focus) |f| {
            map_data.init_tile_focus = f;
        } else return null;
        return map_data;
    }
};
