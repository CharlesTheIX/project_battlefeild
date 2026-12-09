const std = @import("std");
const rl = @import("raylib");

const SpriteRecData = struct {
    core: ?rl.Rectangle = null,
    upper: ?rl.Rectangle = null,
    lower: ?rl.Rectangle = null,
    hitbox: ?rl.Rectangle = null,
};

const SpriteDirectionOffsets = struct {
    up: ?rl.Vector2 = null,
    down: ?rl.Vector2 = null,
    left: ?rl.Vector2 = null,
    right: ?rl.Vector2 = null,
    up_left: ?rl.Vector2 = null,
    up_right: ?rl.Vector2 = null,
    down_left: ?rl.Vector2 = null,
    down_right: ?rl.Vector2 = null,
};

pub const SpriteStateData = struct {
    speed: ?f32 = null,
    timeout: ?f32 = null,
    frame_count: ?u8 = null,
    cycle_counts: ?[2]u8 = null,
    frame_duration: ?f32 = null,
    rec_data: SpriteRecData = .{},
    spritesheet_offset: ?rl.Vector2 = null,
    direction_offsets: SpriteDirectionOffsets = .{},
};

pub const SpriteData = struct {
    run: SpriteStateData = .{},
    rest: SpriteStateData = .{},
    idle: SpriteStateData = .{},
    walk: SpriteStateData = .{},

    pub fn extractFromDataSlice(slice: []const u8) ?SpriteData {
        var sprite_data: SpriteData = .{};
        var slice_it = std.mem.splitSequence(u8, slice, "\n");
        while (slice_it.next()) |line| {
            if (line.len == 0) continue;
            if (line[0] == '#') continue;
            var key_value = std.mem.splitSequence(u8, line, "=");
            const key = key_value.next() orelse continue;
            const value = key_value.next() orelse continue;
            if (std.mem.startsWith(u8, key, "run")) SpriteData.extractRunData(&sprite_data, key, value);
            if (std.mem.startsWith(u8, key, "idle")) SpriteData.extractIdleData(&sprite_data, key, value);
            if (std.mem.startsWith(u8, key, "rest")) SpriteData.extractRestData(&sprite_data, key, value);
            if (std.mem.startsWith(u8, key, "walk")) SpriteData.extractWalkData(&sprite_data, key, value);
        }
        return sprite_data;
    }

    fn extractIdleData(sprite_data_ptr: *SpriteData, key: []const u8, value: []const u8) void {
        if (std.mem.eql(u8, key, "idle_speed")) sprite_data_ptr.*.idle.speed = std.fmt.parseFloat(f32, value) catch return;
        if (std.mem.eql(u8, key, "idle_timeout")) sprite_data_ptr.*.idle.timeout = std.fmt.parseFloat(f32, value) catch return;
        if (std.mem.eql(u8, key, "idle_frame_duration")) sprite_data_ptr.*.idle.frame_duration = std.fmt.parseFloat(f32, value) catch return;
        if (std.mem.eql(u8, key, "idle_frame_count")) sprite_data_ptr.*.idle.frame_count = std.fmt.parseInt(u8, value, 10) catch return;
        if (std.mem.eql(u8, key, "idle_cycle_counts")) {
            var counts_it = std.mem.splitSequence(u8, value, ",");
            const first = counts_it.next() orelse return;
            const second = counts_it.next() orelse return;
            sprite_data_ptr.*.idle.cycle_counts = .{ std.fmt.parseInt(u8, first, 10) catch return, std.fmt.parseInt(u8, second, 10) catch return };
        }
        if (std.mem.eql(u8, key, "idle_spritesheet_offset")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.idle.spritesheet_offset = rl.Vector2.init(std.fmt.parseFloat(f32, x) catch return, std.fmt.parseFloat(f32, y) catch return);
        }
        if (std.mem.eql(u8, key, "idle_rec_core")) {
            var rect_it = std.mem.splitSequence(u8, value, ",");
            const x = rect_it.next() orelse return;
            const y = rect_it.next() orelse return;
            const w = rect_it.next() orelse return;
            const h = rect_it.next() orelse return;
            sprite_data_ptr.*.idle.rec_data.core = rl.Rectangle.init(std.fmt.parseFloat(f32, x) catch return, std.fmt.parseFloat(f32, y) catch return, std.fmt.parseFloat(f32, w) catch return, std.fmt.parseFloat(f32, h) catch return);
        }
        if (std.mem.eql(u8, key, "idle_rec_upper")) {
            var rect_it = std.mem.splitSequence(u8, value, ",");
            const x = rect_it.next() orelse return;
            const y = rect_it.next() orelse return;
            const w = rect_it.next() orelse return;
            const h = rect_it.next() orelse return;
            sprite_data_ptr.*.idle.rec_data.upper = rl.Rectangle.init(std.fmt.parseFloat(f32, x) catch return, std.fmt.parseFloat(f32, y) catch return, std.fmt.parseFloat(f32, w) catch return, std.fmt.parseFloat(f32, h) catch return);
        }
        if (std.mem.eql(u8, key, "idle_rec_lower")) {
            var rect_it = std.mem.splitSequence(u8, value, ",");
            const x = rect_it.next() orelse return;
            const y = rect_it.next() orelse return;
            const w = rect_it.next() orelse return;
            const h = rect_it.next() orelse return;
            sprite_data_ptr.*.idle.rec_data.lower = rl.Rectangle.init(std.fmt.parseFloat(f32, x) catch return, std.fmt.parseFloat(f32, y) catch return, std.fmt.parseFloat(f32, w) catch return, std.fmt.parseFloat(f32, h) catch return);
        }
        if (std.mem.eql(u8, key, "idle_rec_hitbox")) {
            var rect_it = std.mem.splitSequence(u8, value, ",");
            const x = rect_it.next() orelse return;
            const y = rect_it.next() orelse return;
            const w = rect_it.next() orelse return;
            const h = rect_it.next() orelse return;
            sprite_data_ptr.*.idle.rec_data.hitbox = rl.Rectangle.init(std.fmt.parseFloat(f32, x) catch return, std.fmt.parseFloat(f32, y) catch return, std.fmt.parseFloat(f32, w) catch return, std.fmt.parseFloat(f32, h) catch return);
        }
        if (std.mem.eql(u8, key, "idle_direction_offset_down")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.idle.direction_offsets.down = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "idle_direction_offset_down_right")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.idle.direction_offsets.down_right = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "idle_direction_offset_right")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.idle.direction_offsets.right = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "idle_direction_offset_up_right")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.idle.direction_offsets.up_right = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "idle_direction_offset_up")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.idle.direction_offsets.up = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "idle_direction_offset_up_left")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.idle.direction_offsets.up_left = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "idle_direction_offset_left")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.idle.direction_offsets.left = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "idle_direction_offset_down_left")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.idle.direction_offsets.down_left = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
    }

    fn extractRestData(sprite_data_ptr: *SpriteData, key: []const u8, value: []const u8) void {
        if (std.mem.eql(u8, key, "rest_speed")) sprite_data_ptr.*.rest.speed = std.fmt.parseFloat(f32, value) catch return;
        if (std.mem.eql(u8, key, "rest_timeout")) sprite_data_ptr.*.rest.timeout = std.fmt.parseFloat(f32, value) catch return;
        if (std.mem.eql(u8, key, "rest_frame_duration")) sprite_data_ptr.*.rest.frame_duration = std.fmt.parseFloat(f32, value) catch return;
        if (std.mem.eql(u8, key, "rest_frame_count")) sprite_data_ptr.*.rest.frame_count = std.fmt.parseInt(u8, value, 10) catch return;
        if (std.mem.eql(u8, key, "rest_cycle_counts")) {
            var counts_it = std.mem.splitSequence(u8, value, ",");
            const first = counts_it.next() orelse return;
            const second = counts_it.next() orelse return;
            sprite_data_ptr.*.rest.cycle_counts = .{ std.fmt.parseInt(u8, first, 10) catch return, std.fmt.parseInt(u8, second, 10) catch return };
        }
        if (std.mem.eql(u8, key, "rest_spritesheet_offset")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.rest.spritesheet_offset = rl.Vector2.init(std.fmt.parseFloat(f32, x) catch return, std.fmt.parseFloat(f32, y) catch return);
        }
        if (std.mem.eql(u8, key, "rest_rec_core")) {
            var rect_it = std.mem.splitSequence(u8, value, ",");
            const x = rect_it.next() orelse return;
            const y = rect_it.next() orelse return;
            const w = rect_it.next() orelse return;
            const h = rect_it.next() orelse return;
            sprite_data_ptr.*.rest.rec_data.core = rl.Rectangle.init(std.fmt.parseFloat(f32, x) catch return, std.fmt.parseFloat(f32, y) catch return, std.fmt.parseFloat(f32, w) catch return, std.fmt.parseFloat(f32, h) catch return);
        }
        if (std.mem.eql(u8, key, "rest_rec_upper")) {
            var rect_it = std.mem.splitSequence(u8, value, ",");
            const x = rect_it.next() orelse return;
            const y = rect_it.next() orelse return;
            const w = rect_it.next() orelse return;
            const h = rect_it.next() orelse return;
            sprite_data_ptr.*.rest.rec_data.upper = rl.Rectangle.init(std.fmt.parseFloat(f32, x) catch return, std.fmt.parseFloat(f32, y) catch return, std.fmt.parseFloat(f32, w) catch return, std.fmt.parseFloat(f32, h) catch return);
        }
        if (std.mem.eql(u8, key, "rest_rec_lower")) {
            var rect_it = std.mem.splitSequence(u8, value, ",");
            const x = rect_it.next() orelse return;
            const y = rect_it.next() orelse return;
            const w = rect_it.next() orelse return;
            const h = rect_it.next() orelse return;
            sprite_data_ptr.*.rest.rec_data.lower = rl.Rectangle.init(std.fmt.parseFloat(f32, x) catch return, std.fmt.parseFloat(f32, y) catch return, std.fmt.parseFloat(f32, w) catch return, std.fmt.parseFloat(f32, h) catch return);
        }
        if (std.mem.eql(u8, key, "rest_rec_hitbox")) {
            var rect_it = std.mem.splitSequence(u8, value, ",");
            const x = rect_it.next() orelse return;
            const y = rect_it.next() orelse return;
            const w = rect_it.next() orelse return;
            const h = rect_it.next() orelse return;
            sprite_data_ptr.*.rest.rec_data.hitbox = rl.Rectangle.init(std.fmt.parseFloat(f32, x) catch return, std.fmt.parseFloat(f32, y) catch return, std.fmt.parseFloat(f32, w) catch return, std.fmt.parseFloat(f32, h) catch return);
        }
        if (std.mem.eql(u8, key, "rest_direction_offset_down")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.rest.direction_offsets.down = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "rest_direction_offset_down_right")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.rest.direction_offsets.down_right = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "rest_direction_offset_right")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.rest.direction_offsets.right = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "rest_direction_offset_up_right")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.rest.direction_offsets.up_right = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "rest_direction_offset_up")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.rest.direction_offsets.up = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "rest_direction_offset_up_left")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.rest.direction_offsets.up_left = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "rest_direction_offset_left")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.rest.direction_offsets.left = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "rest_direction_offset_down_left")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.rest.direction_offsets.down_left = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
    }

    fn extractRunData(sprite_data_ptr: *SpriteData, key: []const u8, value: []const u8) void {
        if (std.mem.eql(u8, key, "run_speed")) sprite_data_ptr.*.run.speed = std.fmt.parseFloat(f32, value) catch return;
        if (std.mem.eql(u8, key, "run_timeout")) sprite_data_ptr.*.run.timeout = std.fmt.parseFloat(f32, value) catch return;
        if (std.mem.eql(u8, key, "run_frame_duration")) sprite_data_ptr.*.run.frame_duration = std.fmt.parseFloat(f32, value) catch return;
        if (std.mem.eql(u8, key, "run_frame_count")) sprite_data_ptr.*.run.frame_count = std.fmt.parseInt(u8, value, 10) catch return;
        if (std.mem.eql(u8, key, "run_cycle_counts")) {
            var counts_it = std.mem.splitSequence(u8, value, ",");
            const first = counts_it.next() orelse return;
            const second = counts_it.next() orelse return;
            sprite_data_ptr.*.run.cycle_counts = .{ std.fmt.parseInt(u8, first, 10) catch return, std.fmt.parseInt(u8, second, 10) catch return };
        }
        if (std.mem.eql(u8, key, "run_spritesheet_offset")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.run.spritesheet_offset = rl.Vector2.init(std.fmt.parseFloat(f32, x) catch return, std.fmt.parseFloat(f32, y) catch return);
        }
        if (std.mem.eql(u8, key, "run_rec_core")) {
            var rect_it = std.mem.splitSequence(u8, value, ",");
            const x = rect_it.next() orelse return;
            const y = rect_it.next() orelse return;
            const w = rect_it.next() orelse return;
            const h = rect_it.next() orelse return;
            sprite_data_ptr.*.run.rec_data.core = rl.Rectangle.init(std.fmt.parseFloat(f32, x) catch return, std.fmt.parseFloat(f32, y) catch return, std.fmt.parseFloat(f32, w) catch return, std.fmt.parseFloat(f32, h) catch return);
        }
        if (std.mem.eql(u8, key, "run_rec_upper")) {
            var rect_it = std.mem.splitSequence(u8, value, ",");
            const x = rect_it.next() orelse return;
            const y = rect_it.next() orelse return;
            const w = rect_it.next() orelse return;
            const h = rect_it.next() orelse return;
            sprite_data_ptr.*.run.rec_data.upper = rl.Rectangle.init(std.fmt.parseFloat(f32, x) catch return, std.fmt.parseFloat(f32, y) catch return, std.fmt.parseFloat(f32, w) catch return, std.fmt.parseFloat(f32, h) catch return);
        }
        if (std.mem.eql(u8, key, "run_rec_lower")) {
            var rect_it = std.mem.splitSequence(u8, value, ",");
            const x = rect_it.next() orelse return;
            const y = rect_it.next() orelse return;
            const w = rect_it.next() orelse return;
            const h = rect_it.next() orelse return;
            sprite_data_ptr.*.run.rec_data.lower = rl.Rectangle.init(std.fmt.parseFloat(f32, x) catch return, std.fmt.parseFloat(f32, y) catch return, std.fmt.parseFloat(f32, w) catch return, std.fmt.parseFloat(f32, h) catch return);
        }
        if (std.mem.eql(u8, key, "run_rec_hitbox")) {
            var rect_it = std.mem.splitSequence(u8, value, ",");
            const x = rect_it.next() orelse return;
            const y = rect_it.next() orelse return;
            const w = rect_it.next() orelse return;
            const h = rect_it.next() orelse return;
            sprite_data_ptr.*.run.rec_data.hitbox = rl.Rectangle.init(std.fmt.parseFloat(f32, x) catch return, std.fmt.parseFloat(f32, y) catch return, std.fmt.parseFloat(f32, w) catch return, std.fmt.parseFloat(f32, h) catch return);
        }
        if (std.mem.eql(u8, key, "run_direction_offset_down")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.run.direction_offsets.down = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "run_direction_offset_down_right")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.run.direction_offsets.down_right = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "run_direction_offset_right")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.run.direction_offsets.right = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "run_direction_offset_up_right")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.run.direction_offsets.up_right = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "run_direction_offset_up")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.run.direction_offsets.up = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "run_direction_offset_up_left")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.run.direction_offsets.up_left = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "run_direction_offset_left")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.run.direction_offsets.left = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "run_direction_offset_down_left")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.run.direction_offsets.down_left = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
    }

    fn extractWalkData(sprite_data_ptr: *SpriteData, key: []const u8, value: []const u8) void {
        if (std.mem.eql(u8, key, "walk_speed")) sprite_data_ptr.*.walk.speed = std.fmt.parseFloat(f32, value) catch return;
        if (std.mem.eql(u8, key, "walk_timeout")) sprite_data_ptr.*.walk.timeout = std.fmt.parseFloat(f32, value) catch return;
        if (std.mem.eql(u8, key, "walk_frame_duration")) sprite_data_ptr.*.walk.frame_duration = std.fmt.parseFloat(f32, value) catch return;
        if (std.mem.eql(u8, key, "walk_frame_count")) sprite_data_ptr.*.walk.frame_count = std.fmt.parseInt(u8, value, 10) catch return;
        if (std.mem.eql(u8, key, "walk_cycle_counts")) {
            var counts_it = std.mem.splitSequence(u8, value, ",");
            const first = counts_it.next() orelse return;
            const second = counts_it.next() orelse return;
            sprite_data_ptr.*.walk.cycle_counts = .{ std.fmt.parseInt(u8, first, 10) catch return, std.fmt.parseInt(u8, second, 10) catch return };
        }
        if (std.mem.eql(u8, key, "walk_spritesheet_offset")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.walk.spritesheet_offset = rl.Vector2.init(std.fmt.parseFloat(f32, x) catch return, std.fmt.parseFloat(f32, y) catch return);
        }
        if (std.mem.eql(u8, key, "walk_rec_core")) {
            var rect_it = std.mem.splitSequence(u8, value, ",");
            const x = rect_it.next() orelse return;
            const y = rect_it.next() orelse return;
            const w = rect_it.next() orelse return;
            const h = rect_it.next() orelse return;
            sprite_data_ptr.*.walk.rec_data.core = rl.Rectangle.init(std.fmt.parseFloat(f32, x) catch return, std.fmt.parseFloat(f32, y) catch return, std.fmt.parseFloat(f32, w) catch return, std.fmt.parseFloat(f32, h) catch return);
        }
        if (std.mem.eql(u8, key, "walk_rec_upper")) {
            var rect_it = std.mem.splitSequence(u8, value, ",");
            const x = rect_it.next() orelse return;
            const y = rect_it.next() orelse return;
            const w = rect_it.next() orelse return;
            const h = rect_it.next() orelse return;
            sprite_data_ptr.*.walk.rec_data.upper = rl.Rectangle.init(std.fmt.parseFloat(f32, x) catch return, std.fmt.parseFloat(f32, y) catch return, std.fmt.parseFloat(f32, w) catch return, std.fmt.parseFloat(f32, h) catch return);
        }
        if (std.mem.eql(u8, key, "walk_rec_lower")) {
            var rect_it = std.mem.splitSequence(u8, value, ",");
            const x = rect_it.next() orelse return;
            const y = rect_it.next() orelse return;
            const w = rect_it.next() orelse return;
            const h = rect_it.next() orelse return;
            sprite_data_ptr.*.walk.rec_data.lower = rl.Rectangle.init(std.fmt.parseFloat(f32, x) catch return, std.fmt.parseFloat(f32, y) catch return, std.fmt.parseFloat(f32, w) catch return, std.fmt.parseFloat(f32, h) catch return);
        }
        if (std.mem.eql(u8, key, "walk_rec_hitbox")) {
            var rect_it = std.mem.splitSequence(u8, value, ",");
            const x = rect_it.next() orelse return;
            const y = rect_it.next() orelse return;
            const w = rect_it.next() orelse return;
            const h = rect_it.next() orelse return;
            sprite_data_ptr.*.walk.rec_data.hitbox = rl.Rectangle.init(std.fmt.parseFloat(f32, x) catch return, std.fmt.parseFloat(f32, y) catch return, std.fmt.parseFloat(f32, w) catch return, std.fmt.parseFloat(f32, h) catch return);
        }
        if (std.mem.eql(u8, key, "walk_direction_offset_down")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.walk.direction_offsets.down = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "walk_direction_offset_down_right")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.walk.direction_offsets.down_right = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "walk_direction_offset_right")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.walk.direction_offsets.right = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "walk_direction_offset_up_right")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.walk.direction_offsets.up_right = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "walk_direction_offset_up")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.walk.direction_offsets.up = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "walk_direction_offset_up_left")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.walk.direction_offsets.up_left = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "walk_direction_offset_left")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.walk.direction_offsets.left = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
        if (std.mem.eql(u8, key, "walk_direction_offset_down_left")) {
            var offset_it = std.mem.splitSequence(u8, value, ",");
            const x = offset_it.next() orelse return;
            const y = offset_it.next() orelse return;
            sprite_data_ptr.*.walk.direction_offsets.down_left = rl.Vector2{ .x = std.fmt.parseFloat(f32, x) catch return, .y = std.fmt.parseFloat(f32, y) catch return };
        }
    }
};
