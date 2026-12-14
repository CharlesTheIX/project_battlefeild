const std = @import("std");
const rl = @import("raylib");
const AssetData = @import("../../assets/root.zig").AssetData;

const DrawAssetImageTextureOpts = struct { src_rec: ?rl.Rectangle = null, origin: rl.Vector2 = .zero(), rotation: f32 = 0.0, tint: rl.Color = .white };
pub fn drawAssetImageTexture(tex: ?rl.Texture2D, asset_name: AssetData, dest_rec: rl.Rectangle, opts: DrawAssetImageTextureOpts) void {
    if (tex) |_tex| {
        const asset_data = asset_name.toImageData();
        if (asset_data) |data| {
            const tint = opts.tint;
            const origin = opts.origin;
            const rotation = opts.rotation;
            const src_rec = rl.Rectangle.init(0, 0, @as(f32, @floatFromInt(data.width)), @as(f32, @floatFromInt(data.height)));
            rl.drawTexturePro(_tex, src_rec, dest_rec, origin, rotation, tint);
        } else std.debug.print("Failed to get asset data\n", .{});
    }
}
