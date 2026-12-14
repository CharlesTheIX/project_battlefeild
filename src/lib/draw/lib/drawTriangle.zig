const rl = @import("raylib");

const DrawTriangleOpts = struct { color: rl.Color = .white };
pub fn drawTriangle(p1_ptr: *rl.Vector2, p2_ptr: *rl.Vector2, p3_ptr: *rl.Vector2, opts: DrawTriangleOpts) void {
    rl.drawTriangle(p1_ptr.*, p2_ptr.*, p3_ptr.*, opts.color);
}
