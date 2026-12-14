const std = @import("std");
const rl = @import("raylib");
const AssetData = @import("lib/asset_data.zig").AssetData;
const AssetImage = @import("lib/asset_image.zig").AssetImage;
const drawText = @import("../draw/root.zig").drawText;

const DrawAssetDataDetailsOpts = struct { font: ?rl.Font = null, font_size: u8 = 16, color: rl.Color = rl.Color.black };
pub fn drawAssetDataDetails(pos_ptr: *rl.Vector2, allocator: std.mem.Allocator, opts: DrawAssetDataDetailsOpts) void {
    const font = opts.font;
    const color = opts.color;
    const font_size = opts.font_size;
    const font_size_f32 = @as(f32, @floatFromInt(opts.font_size));
    drawText(allocator, font, "Asset Data Details", pos_ptr, .{ .font_size = font_size * 2, .color = color });
    pos_ptr.*.y += font_size_f32 * 2;
    for (AssetData.arr()) |asset_data| {
        const label = std.fmt.allocPrint(allocator, "-- Asset Data: {s}", .{asset_data.toSlice(.{})}) catch "-- Asset Data: Unknown";
        drawText(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
        allocator.free(label);
        pos_ptr.*.y += font_size_f32;
    }
}

const DrawAssetImageDetailsOpts = struct { font: ?rl.Font = null, font_size: u8 = 16, color: rl.Color = rl.Color.black };
pub fn drawAssetImageDetails(pos_ptr: *rl.Vector2, allocator: std.mem.Allocator, opts: DrawAssetImageDetailsOpts) void {
    const font = opts.font;
    const color = opts.color;
    const font_size = opts.font_size;
    const font_size_f32 = @as(f32, @floatFromInt(opts.font_size));
    drawText(allocator, font, "Asset Image Details", pos_ptr, .{ .font_size = font_size * 2, .color = color });
    pos_ptr.*.y += font_size_f32 * 2;
    for (AssetImage.arr()) |asset_image| {
        const label = std.fmt.allocPrint(allocator, "-- Asset Image: {s}", .{asset_image.toSlice(.{})}) catch "-- Asset Image: Unknown";
        drawText(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
        allocator.free(label);
        pos_ptr.*.y += font_size_f32;
    }
}
