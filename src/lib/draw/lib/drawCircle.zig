const rl = @import("raylib");

const DrawCircleOpts = struct { thickness: f32 = 0, color: rl.Color = .white };
pub fn drawCircle(centre: rl.Vector2, radius: f32, opts: DrawCircleOpts) void {
    if (opts.thickness <= 0) {
        rl.drawCircleV(centre, radius, opts.color);
    } else rl.drawCircleLinesV(centre, radius, opts.color);
}
