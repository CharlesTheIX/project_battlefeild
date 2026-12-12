const rl = @import("raylib");
const Sprite = @import("root.zig").Sprite;
const SpriteState = @import("lib/sprite_state.zig").SpriteState;
const SpriteDirection = @import("lib/sprite_direction.zig").SpriteDirection;
const SpriteStateData = @import("lib/sprite_state_data.zig").SpriteStateData;

pub fn getSpriteStateData(sprite_ptr: *Sprite) ?SpriteStateData {
    if (sprite_ptr.*.sprite_data) |state_data| {
        return switch (sprite_ptr.*.state) {
            .Run => state_data.run,
            .Idle => state_data.idle,
            .Walk => state_data.walk,
            .Rest => state_data.rest,
        };
    } else return null;
}

pub fn getSpriteSpeed(sprite_ptr: *Sprite) ?f32 {
    const sprite_state_data = getSpriteStateData(sprite_ptr);
    if (sprite_state_data) |state_data| {
        return state_data.speed;
    } else return null;
}

pub fn getSpriteTimeout(sprite_ptr: *Sprite) ?f32 {
    const sprite_state_data = getSpriteStateData(sprite_ptr);
    if (sprite_state_data) |state_data| {
        return state_data.timeout;
    } else return null;
}

pub fn getSpriteFrameCount(sprite_ptr: *Sprite) ?u32 {
    const sprite_state_data = getSpriteStateData(sprite_ptr);
    if (sprite_state_data) |state_data| {
        return state_data.frame_count;
    } else return null;
}

pub fn getSpriteCycleCounts(sprite_ptr: *Sprite) ?[2]u8 {
    const sprite_state_data = getSpriteStateData(sprite_ptr);
    if (sprite_state_data) |state_data| {
        return state_data.cycle_counts;
    } else return null;
}

pub fn getSpriteFrameDuration(sprite_ptr: *Sprite) ?f32 {
    const sprite_state_data = getSpriteStateData(sprite_ptr);
    if (sprite_state_data) |state_data| {
        return state_data.frame_duration;
    } else return null;
}

pub fn getSpriteRecData(sprite_ptr: *Sprite, rec: enum { Core, Upper, Lower, Hitbox }) ?rl.Rectangle {
    const sprite_state_data = getSpriteStateData(sprite_ptr);
    if (sprite_state_data) |state_data| {
        return switch (rec) {
            .Core => state_data.core,
            .Upper => state_data.upper,
            .Lower => state_data.lower,
            .Hitbox => state_data.hitbox,
        };
    } else return null;
}

pub fn getSpriteFocusOffset(sprite_ptr: *Sprite) ?rl.Point {
    const sprite_state_data = getSpriteStateData(sprite_ptr);
    if (sprite_state_data) |state_data| {
        return state_data.focus_offset;
    } else return null;
}

pub fn getSpriteSpritesheetOffset(sprite_ptr: *Sprite) ?rl.Point {
    const sprite_state_data = getSpriteStateData(sprite_ptr);
    if (sprite_state_data) |state_data| {
        return state_data.spritesheet_offset;
    } else return null;
}

pub fn getSpriteDirectionOffset(sprite_ptr: *Sprite, direction: SpriteDirection) ?f32 {
    const core_rec = getSpriteRecData(sprite_ptr, .Core);
    if (core_rec) |core| {
        var multiplier: u8 = 0;
        const frame_height = core.height;
        switch (direction) {
            .Down => multiplier = 0,
            .DownRight => multiplier = 1,
            .Right => multiplier = 2,
            .UpRight => multiplier = 3,
            .Up => multiplier = 4,
            .UpLeft => multiplier = 5,
            .Left => multiplier = 6,
            .DownLeft => multiplier = 7,
        }
        return frame_height * @as(f32, @floatFromInt(multiplier));
    } else return null;
}
