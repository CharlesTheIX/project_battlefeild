const rl = @import("raylib");

const DrawLineOpts = struct { thickness: f32 = 0, color: rl.Color = .white };
pub fn drawLine(p1_ptr: *rl.Vector2, p2_ptr: *rl.Vector2, opts: DrawLineOpts) void {
    if (opts.thickness <= 0) {
        rl.drawLineV(p1_ptr.*, p2_ptr.*, opts.color);
    } else rl.drawLineEx(p1_ptr.*, p2_ptr.*, opts.thickness, opts.color);
}
