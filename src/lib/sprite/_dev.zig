const std = @import("std");
const rl = @import("raylib");
const utils = @import("utils.zig");
const Draw = @import("../draw.zig").Draw;
const Sprite = @import("root.zig").Sprite;

const DrawSpriteDetailsOpts = struct { font: ?rl.Font = null, font_size: u8 = 16, color: rl.Color = rl.Color.black };
pub fn drawSpriteDetails(sprite_ptr: *Sprite, pos_ptr: *rl.Vector2, allocator: std.mem.Allocator, opts: DrawSpriteDetailsOpts) void {
    const font = opts.font;
    const color = opts.color;
    const font_size = opts.font_size;
    const font_size_f32 = @as(f32, @floatFromInt(opts.font_size));
    Draw.text(allocator, font, "Sprite Details", pos_ptr, .{ .font_size = font_size * 2, .color = color });
    pos_ptr.*.y += font_size_f32 * 2;

    var label = std.fmt.allocPrint(allocator, "-- Sprite Name: {s}", .{sprite_ptr.*.sprite_name}) catch "-- Sprite Name: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- State: {s}", .{sprite_ptr.*.state.toSlice(.{})}) catch "-- State: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Direction: {s}", .{sprite_ptr.*.direction.toSlice(.{})}) catch "-- Direction: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Current Frame: {d}", .{sprite_ptr.*.current_frame}) catch "-- Frame: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Frame Elapsed: {d}", .{sprite_ptr.*.frame_elapsed}) catch "-- Frame Elapsed: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Movement Type: {s}", .{sprite_ptr.*.movement_type.toSlice(.{})}) catch "-- Movement Type: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Position: ({d}, {d})", .{ sprite_ptr.*.pos.x, sprite_ptr.*.pos.y }) catch "-- Position: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    const sprite_cycle_counts = utils.getSpriteCycleCounts(sprite_ptr);
    if (sprite_cycle_counts) |cycle_counts| {
        label = std.fmt.allocPrint(allocator, "-- State Cycle Counts: ({d}, {d})", .{ cycle_counts[0], cycle_counts[1] }) catch "-- State Cycle Counts: Unknown";
    } else label = std.fmt.allocPrint(allocator, "-- State Cycle Counts: Unknown", .{}) catch "-- State Cycle Counts: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    const sprite_direction_offset = utils.getSpriteDirectionOffset(sprite_ptr, sprite_ptr.*.direction);
    if (sprite_direction_offset) |direction_offset| {
        label = std.fmt.allocPrint(allocator, "-- State Direction Offset: {d}", .{direction_offset}) catch "-- State Direction Offset: Unknown";
    } else label = std.fmt.allocPrint(allocator, "-- State Direction Offset: Unknown", .{}) catch "-- State Direction Offset: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    const sprite_focus_offset = utils.getSpriteFocusOffset(sprite_ptr);
    if (sprite_focus_offset) |focus_offset| {
        label = std.fmt.allocPrint(allocator, "-- State Focus Offset: ({d}, {d})", .{ focus_offset.x, focus_offset.y }) catch "-- State Focus Offset: Unknown";
    } else label = std.fmt.allocPrint(allocator, "-- State Focus Offset: Unknown", .{}) catch "-- State Focus Offset: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    const sprite_frame_count = utils.getSpriteFrameCount(sprite_ptr);
    if (sprite_frame_count) |frame_count| {
        label = std.fmt.allocPrint(allocator, "-- State Frame Count: {d}", .{frame_count}) catch "-- State Frame Count: Unknown";
    } else label = std.fmt.allocPrint(allocator, "-- State Frame Count: Unknown", .{}) catch "-- State Frame Count: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    const sprite_frame_duration = utils.getSpriteFrameDuration(sprite_ptr);
    if (sprite_frame_duration) |frame_duration| {
        label = std.fmt.allocPrint(allocator, "-- State Frame Duration: {d}", .{frame_duration}) catch "-- State Frame Duration: Unknown";
    } else label = std.fmt.allocPrint(allocator, "-- State Frame Duration: Unknown", .{}) catch "-- State Frame Duration: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    const sprite_rec_core = utils.getSpriteRecData(sprite_ptr, .Core);
    if (sprite_rec_core) |rec_core| {
        label = std.fmt.allocPrint(allocator, "-- State Rec Core: ({d}, {d}, {d}, {d})", .{ rec_core.x, rec_core.y, rec_core.width, rec_core.height }) catch "-- State Rec Core: Unknown";
    } else label = std.fmt.allocPrint(allocator, "-- State Rec Core: Unknown", .{}) catch "-- State Rec Core: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    const sprite_rec_upper = utils.getSpriteRecData(sprite_ptr, .Upper);
    if (sprite_rec_upper) |rec_upper| {
        label = std.fmt.allocPrint(allocator, "-- State Rec Upper: ({d}, {d}, {d}, {d})", .{ rec_upper.x, rec_upper.y, rec_upper.width, rec_upper.height }) catch "-- State Rec Upper: Unknown";
    } else label = std.fmt.allocPrint(allocator, "-- State Rec Upper: Unknown", .{}) catch "-- State Rec Upper: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    const sprite_rec_lower = utils.getSpriteRecData(sprite_ptr, .Lower);
    if (sprite_rec_lower) |rec_lower| {
        label = std.fmt.allocPrint(allocator, "-- State Rec Lower: ({d}, {d}, {d}, {d})", .{ rec_lower.x, rec_lower.y, rec_lower.width, rec_lower.height }) catch "-- State Rec Lower: Unknown";
    } else label = std.fmt.allocPrint(allocator, "-- State Rec Lower: Unknown", .{}) catch "-- State Rec Lower: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    const sprite_rec_hitbox = utils.getSpriteRecData(sprite_ptr, .Hitbox);
    if (sprite_rec_hitbox) |rec_hitbox| {
        label = std.fmt.allocPrint(allocator, "-- State Rec Hitbox: ({d}, {d}, {d}, {d})", .{ rec_hitbox.x, rec_hitbox.y, rec_hitbox.width, rec_hitbox.height }) catch "-- State Rec Hitbox: Unknown";
    } else label = std.fmt.allocPrint(allocator, "-- State Rec Hitbox: Unknown", .{}) catch "-- State Rec Hitbox: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    const sprite_speed = utils.getSpriteSpeed(sprite_ptr);
    if (sprite_speed) |speed| {
        label = std.fmt.allocPrint(allocator, "-- State Speed: {d}", .{speed}) catch "-- State Speed: Unknown";
    } else label = std.fmt.allocPrint(allocator, "-- State Speed: Unknown", .{}) catch "-- State Speed: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    const sprite_spritesheet_offset = utils.getSpriteSpritesheetOffset(sprite_ptr);
    if (sprite_spritesheet_offset) |spritesheet_offset| {
        label = std.fmt.allocPrint(allocator, "-- State Spritesheet Offset: ({d}, {d})", .{ spritesheet_offset.x, spritesheet_offset.y }) catch "-- State Spritesheet Offset: Unknown";
    } else label = std.fmt.allocPrint(allocator, "-- State Spritesheet Offset: Unknown", .{}) catch "-- State Spritesheet Offset: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    const sprite_timeout = utils.getSpriteTimeout(sprite_ptr);
    if (sprite_timeout) |timeout| {
        label = std.fmt.allocPrint(allocator, "-- State Timeout: {d}", .{timeout}) catch "-- State Timeout: Unknown";
    } else label = std.fmt.allocPrint(allocator, "-- State Timeout: Unknown", .{}) catch "-- State Timeout: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
}
