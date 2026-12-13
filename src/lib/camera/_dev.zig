const std = @import("std");
const rl = @import("raylib");
const Draw = @import("../draw.zig").Draw;
const Camera = @import("root.zig").Camera;

const DrawCameraDetailsOpts = struct { font: ?rl.Font = null, font_size: u8 = 16, color: rl.Color = rl.Color.black };
pub fn drawCameraDetails(camera_ptr: *Camera, pos_ptr: *rl.Vector2, allocator: std.mem.Allocator, opts: DrawCameraDetailsOpts) void {
    const font = opts.font;
    const color = opts.color;
    const font_size = opts.font_size;
    const font_size_f32 = @as(f32, @floatFromInt(opts.font_size));
    Draw.text(allocator, font, "Camera Details", pos_ptr, .{ .font_size = font_size * 2, .color = color });
    pos_ptr.*.y += font_size_f32 * 2;

    var label = std.fmt.allocPrint(allocator, "-- Snap To Map: {s}", .{if (camera_ptr.*.snap_to_map) "true" else "false"}) catch "-- Sprite Snap To Map: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Recentre Active: {s}", .{if (camera_ptr.*.recentre_active) "true" else "false"}) catch "-- Recentre Active: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- State: {s}", .{camera_ptr.*.state.toSlice(.{})}) catch "-- State: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Zoom Min: {d}", .{camera_ptr.*.zoom.min}) catch "-- Zoom Min: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Zoom Max: {d}", .{camera_ptr.*.zoom.max}) catch "-- Zoom Max: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Zoom Speed: {d}", .{camera_ptr.*.zoom.speed}) catch "-- Zoom Speed: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Zoom Target: {d}", .{camera_ptr.*.zoom.target}) catch "-- Zoom Target: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Zoom Lerp Speed: {d}", .{camera_ptr.*.zoom.lerp_speed}) catch "-- Zoom Lerp Speed: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Zoom Update From Mouse: {s}", .{if (camera_ptr.*.zoom.update_from_mouse) "true" else "false"}) catch "-- Zoom Update From Mouse: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Zoom Update From Keyboard: {s}", .{if (camera_ptr.*.zoom.update_from_keyboard) "true" else "false"}) catch "-- Zoom Update From Keyboard: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Rotation Speed: {d}", .{camera_ptr.*.rotation.speed}) catch "-- Rotation Speed: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Rotation Target: {d}", .{camera_ptr.*.rotation.target}) catch "-- Rotation Target: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Rotation Lerp Speed: {d}", .{camera_ptr.*.rotation.lerp_speed}) catch "-- Rotation Lerp Speed: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Rotation Update From Mouse: {s}", .{if (camera_ptr.*.rotation.update_from_mouse) "true" else "false"}) catch "-- Rotation Update From Mouse: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Rotation Update From Keyboard: {s}", .{if (camera_ptr.*.rotation.update_from_keyboard) "true" else "false"}) catch "-- Rotation Update From Keyboard: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Movement Speed: {d}", .{camera_ptr.*.movement.speed}) catch "-- Movement Speed: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Movement Target: ({d}, {d})", .{ camera_ptr.*.movement.target.x, camera_ptr.*.movement.target.y }) catch "-- Movement Target: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Movement Lerp Speed: {d}", .{camera_ptr.*.movement.lerp_speed}) catch "-- Movement Lerp Speed: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Movement Mouse Pan Start: ({d}, {d})", .{ camera_ptr.*.movement.mouse_pan_start.x, camera_ptr.*.movement.mouse_pan_start.y }) catch "-- Movement Mouse Pan Start: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Movement Mouse Pan Target: ({d}, {d})", .{ camera_ptr.*.movement.mouse_pan_target.x, camera_ptr.*.movement.mouse_pan_target.y }) catch "-- Movement Mouse Pan Target: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Movement Mouse Pan Active: {s}", .{if (camera_ptr.*.movement.mouse_pan_active) "true" else "false"}) catch "-- Movement Mouse Pan Active: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Movement Update From Mouse: {s}", .{if (camera_ptr.*.movement.update_from_mouse) "true" else "false"}) catch "-- Movement Update From Mouse: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Movement Update From Click: {s}", .{if (camera_ptr.*.movement.update_from_click) "true" else "false"}) catch "-- Movement Update From Click: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Movement Update From Keyboard: {s}", .{if (camera_ptr.*.movement.update_from_keyboard) "true" else "false"}) catch "-- Movement Update From Keyboard: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Raylib Camera Target: ({d}, {d})", .{ camera_ptr.*.rl_camera.target.x, camera_ptr.*.rl_camera.target.y }) catch "-- Raylib Camera Target: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Raylib Camera Offset: ({d}, {d})", .{ camera_ptr.*.rl_camera.offset.x, camera_ptr.*.rl_camera.offset.y }) catch "-- Raylib Camera Offset: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Raylib Camera Zoom: {d}", .{camera_ptr.*.rl_camera.zoom}) catch "-- Raylib Camera Zoom: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Raylib Camera Rotation: {d}", .{camera_ptr.*.rl_camera.rotation}) catch "-- Raylib Camera Rotation: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;
}
