const rl = @import("raylib");

const DrawTextureOpts = struct { origin: rl.Vector2 = .zero(), rotation: f32 = 0.0, tint: rl.Color = .white };
pub fn drawTexture(tex: ?rl.Texture2D, dest_rec: rl.Rectangle, src_rec: rl.Rectangle, opts: DrawTextureOpts) void {
    if (tex) |_tex| {
        const tint = opts.tint;
        const origin = opts.origin;
        const rotation = opts.rotation;
        rl.drawTexturePro(_tex, src_rec, dest_rec, origin, rotation, tint);
    }
}
