const std = @import("std");
const rl = @import("raylib");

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

pub const AssetData = enum {
    Placeholder,
    Invalid,

    pub fn fromSlice(slice: []const u8) ?AssetImage {
        if (std.mem.eql(u8, slice, "placeholder")) return .Placeholder;
        return .Invalid;
    }

    pub fn toAsset(self: AssetData) ?[]const u8 {
        const embedded_assets = @import("embedded_assets");
        switch (self) {
            .Placeholder => return embedded_assets.placeholder_data,
            .Invalid => return null,
        }
    }

    pub fn toImageData(self: AssetData) ?ImageData {
        const asset_data = self.toAsset();
        if (asset_data) |slice| {
            switch (self) {
                .Placeholder => return ImageData.extractFromDataSlice(slice),
                .Invalid => return null,
            }
        }
        return null;
    }
};

pub const AssetImage = enum {
    Placeholder,
    Invalid,

    pub fn fromSlice(slice: []const u8) ?AssetImage {
        if (std.mem.eql(u8, slice, "placeholder")) return .Placeholder;
        return .Invalid;
    }

    pub fn toAsset(self: AssetImage) ?[]const u8 {
        const embedded_assets = @import("embedded_assets");
        switch (self) {
            .Placeholder => return embedded_assets.placeholder_png,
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

const DrawAssetImageOpts = struct { src_rec: ?rl.Rectangle = null, origin: rl.Vector2 = .zero(), rotation: f32 = 0.0, tint: rl.Color = .white };
pub fn drawAssetImageTexture(texture: ?rl.Texture2D, asset_name: AssetData, dest_rec: rl.Rectangle, opts: DrawAssetImageOpts) void {
    if (texture) |tex| {
        const asset_data = asset_name.toImageData();
        if (asset_data) |data| {
            const tint = opts.tint;
            const origin = opts.origin;
            const rotation = opts.rotation;
            const src_rec = rl.Rectangle.init(0, 0, @as(f32, @floatFromInt(data.width)), @as(f32, @floatFromInt(data.height)));
            rl.drawTexturePro(tex, src_rec, dest_rec, origin, rotation, tint);
            return;
        }
        std.debug.print("Failed to get asset data\n", .{});
    }
}
