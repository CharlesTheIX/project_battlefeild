const rl = @import("raylib");

const DrawGridOpts = struct { tile_size: f32 = 32, color: rl.Color = .white };
pub fn drawGrid(area: rl.Rectangle, opts: DrawGridOpts) void {
    var x = area.x;
    while (x <= area.x + area.width) : (x += opts.tile_size) {
        rl.drawLineV(rl.Vector2.init(x, area.y), rl.Vector2.init(x, area.y + area.height), opts.color);
    }
    var y = area.y;
    while (y <= area.y + area.height) : (y += opts.tile_size) {
        rl.drawLineV(rl.Vector2.init(area.x, y), rl.Vector2.init(area.x + area.width, y), opts.color);
    }
}
