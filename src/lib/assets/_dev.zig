const std = @import("std");
const rl = @import("raylib");
const Draw = @import("../draw.zig").Draw;
const AssetData = @import("lib/asset_data.zig").AssetData;
const AssetImage = @import("lib/asset_image.zig").AssetImage;

const DrawAssetDataDetailsOpts = struct { font: ?rl.Font = null, font_size: u8 = 16, color: rl.Color = rl.Color.black };
pub fn drawAssetDataDetails(pos_ptr: *rl.Vector2, allocator: std.mem.Allocator, opts: DrawAssetDataDetailsOpts) void {
    const font = opts.font;
    const color = opts.color;
    const font_size = opts.font_size;
    Draw.text(allocator, font, "Asset Data Details", pos_ptr, .{ .font_size = font_size * 2, .color = color });
}

const DrawAssetImageDetailsOpts = struct { font: ?rl.Font = null, font_size: u8 = 16, color: rl.Color = rl.Color.black };
pub fn drawAssetImageDetails(pos_ptr: *rl.Vector2, allocator: std.mem.Allocator, opts: DrawAssetImageDetailsOpts) void {
    const font = opts.font;
    const color = opts.color;
    const font_size = opts.font_size;
    Draw.text(allocator, font, "Asset Image Details", pos_ptr, .{ .font_size = font_size * 2, .color = color });
}
