const rl = @import("raylib");

pub const SpriteDirectionOffsets = struct {
    up: ?rl.Vector2 = null,
    down: ?rl.Vector2 = null,
    left: ?rl.Vector2 = null,
    right: ?rl.Vector2 = null,
    up_left: ?rl.Vector2 = null,
    up_right: ?rl.Vector2 = null,
    down_left: ?rl.Vector2 = null,
    down_right: ?rl.Vector2 = null,
};
