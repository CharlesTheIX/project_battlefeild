const rl = @import("raylib");
const SpriteRecData = @import("sprite_rec_data.zig").SpriteRecData;
const SpriteDirectionOffsets = @import("sprite_direction_offsets.zig").SpriteDirectionOffsets;

pub const SpriteStateData = struct {
    speed: ?f32 = null,
    timeout: ?f32 = null,
    frame_count: ?u8 = null,
    cycle_counts: ?[2]u8 = null,
    frame_duration: ?f32 = null,
    rec_data: SpriteRecData = .{},
    focus_offset: ?rl.Vector2 = null,
    spritesheet_offset: ?rl.Vector2 = null,
    direction_offsets: SpriteDirectionOffsets = .{},
};
