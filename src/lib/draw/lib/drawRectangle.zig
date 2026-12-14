const rl = @import("raylib");

const DrawRectangleOpts = struct { color: rl.Color = .white, origin: rl.Vector2 = .zero(), rotation: f32 = 0.0, has_border: bool = false, border_thickness: f32 = 1.0, border_color: rl.Color = .white };
pub fn drawRectangle(rec: rl.Rectangle, opts: DrawRectangleOpts) void {
    rl.drawRectanglePro(rec, opts.origin, opts.rotation, opts.color);
    if (opts.has_border) rl.drawRectangleLinesEx(rec, opts.border_thickness, opts.border_color);
}
