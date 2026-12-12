const rl = @import("raylib");

pub const SpriteRecData = struct {
    core: ?rl.Rectangle = null,
    upper: ?rl.Rectangle = null,
    lower: ?rl.Rectangle = null,
    hitbox: ?rl.Rectangle = null,
};
