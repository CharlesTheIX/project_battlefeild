const std = @import("std");
const rl = @import("raylib");
const Draw = @import("../lib/draw.zig").Draw;
const Camera = @import("../lib/camera_comps/camera.zig").Camera;
const sliceToSentinel = @import("../lib/utils.zig").sliceToSentinel;

pub fn drawCameraScreen(allocator: std.mem.Allocator, pos_ptr: *rl.Vector2, camera_ptr: *Camera, font: ?rl.Font) void {
    Draw.text(allocator, font, "Camera", pos_ptr, .{});
    pos_ptr.*.y += 48;
    const font_size: u8 = 24;
    const zoom = camera_ptr.*.zoom;
    const rl_camera = camera_ptr.*.rl_camera;
    const movement = camera_ptr.*.movement;
    const rotation = camera_ptr.*.rotation;

    var label: []const u8 = "-- Camera Snap to Map";
    const snap_to_map = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (camera_ptr.*.snap_to_map) "Enabled" else "Disabled" }) catch "unknown";
    const snap_to_map_sentinel = sliceToSentinel(allocator, snap_to_map);
    Draw.text(allocator, font, snap_to_map_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(snap_to_map);
    allocator.free(snap_to_map_sentinel);

    label = "-- Camera State";
    const camera_state = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, camera_ptr.*.state.toSlice(.{}) }) catch "unknown";
    const camera_state_sentinel = sliceToSentinel(allocator, camera_state);
    Draw.text(allocator, font, camera_state_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(camera_state);
    allocator.free(camera_state_sentinel);

    label = "-- Camera Movement Speed";
    const movement_speed = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, movement.speed }) catch "unknown";
    const movement_speed_sentinel = sliceToSentinel(allocator, movement_speed);
    Draw.text(allocator, font, movement_speed_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(movement_speed);
    allocator.free(movement_speed_sentinel);

    label = "-- Camera Movement Target";
    const movement_target = std.fmt.allocPrint(allocator, "{s}: {d}, {d}", .{ label, movement.target.x, movement.target.y }) catch "unknown";
    const movement_target_sentinel = sliceToSentinel(allocator, movement_target);
    Draw.text(allocator, font, movement_target_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(movement_target);
    allocator.free(movement_target_sentinel);

    label = "-- Camera Movement Lerp Speed";
    const movement_lerp_speed = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, movement.lerp_speed }) catch "unknown";
    const movement_lerp_speed_sentinel = sliceToSentinel(allocator, movement_lerp_speed);
    Draw.text(allocator, font, movement_lerp_speed_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(movement_lerp_speed);
    allocator.free(movement_lerp_speed_sentinel);

    label = "-- Camera Movement Mouse Pan Start";
    const movement_mouse_pan_start = std.fmt.allocPrint(allocator, "{s}: {d}, {d}", .{ label, movement.mouse_pan_start.x, movement.mouse_pan_start.y }) catch "unknown";
    const movement_mouse_pan_start_sentinel = sliceToSentinel(allocator, movement_mouse_pan_start);
    Draw.text(allocator, font, movement_mouse_pan_start_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(movement_mouse_pan_start);
    allocator.free(movement_mouse_pan_start_sentinel);

    label = "-- Camera Movement Mouse Pan Target";
    const movement_mouse_pan_target = std.fmt.allocPrint(allocator, "{s}: {d}, {d}", .{ label, movement.mouse_pan_target.x, movement.mouse_pan_target.y }) catch "unknown";
    const movement_mouse_pan_target_sentinel = sliceToSentinel(allocator, movement_mouse_pan_target);
    Draw.text(allocator, font, movement_mouse_pan_target_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(movement_mouse_pan_target);
    allocator.free(movement_mouse_pan_target_sentinel);

    label = "-- Camera Movement Mouse Pan Active";
    const movement_mouse_pan_active = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (movement.mouse_pan_active) "true" else "false" }) catch "unknown";
    const movement_mouse_pan_active_sentinel = sliceToSentinel(allocator, movement_mouse_pan_active);
    Draw.text(allocator, font, movement_mouse_pan_active_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(movement_mouse_pan_active);
    allocator.free(movement_mouse_pan_active_sentinel);

    label = "-- Camera Movement Update From Mouse";
    const movement_update_from_mouse = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (movement.update_from_mouse) "true" else "false" }) catch "unknown";
    const movement_update_from_mouse_sentinel = sliceToSentinel(allocator, movement_update_from_mouse);
    Draw.text(allocator, font, movement_update_from_mouse_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(movement_update_from_mouse);
    allocator.free(movement_update_from_mouse_sentinel);

    label = "-- Camera Movement Update From Click";
    const movement_update_from_click = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (movement.update_from_click) "true" else "false" }) catch "unknown";
    const movement_update_from_click_sentinel = sliceToSentinel(allocator, movement_update_from_click);
    Draw.text(allocator, font, movement_update_from_click_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(movement_update_from_click);
    allocator.free(movement_update_from_click_sentinel);

    label = "-- Camera Movement Update From Keyboard";
    const movement_update_from_keyboard = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (movement.update_from_keyboard) "true" else "false" }) catch "unknown";
    const movement_update_from_keyboard_sentinel = sliceToSentinel(allocator, movement_update_from_keyboard);
    Draw.text(allocator, font, movement_update_from_keyboard_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(movement_update_from_keyboard);
    allocator.free(movement_update_from_keyboard_sentinel);

    label = "-- Camera Rotation Speed";
    const rotation_speed = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, rotation.speed }) catch "unknown";
    const rotation_speed_sentinel = sliceToSentinel(allocator, rotation_speed);
    Draw.text(allocator, font, rotation_speed_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(rotation_speed);
    allocator.free(rotation_speed_sentinel);

    label = "-- Camera Rotation Target";
    const rotation_target = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, rotation.target }) catch "unknown";
    const rotation_target_sentinel = sliceToSentinel(allocator, rotation_target);
    Draw.text(allocator, font, rotation_target_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(rotation_target);
    allocator.free(rotation_target_sentinel);

    label = "-- Camera Rotation Lerp Speed";
    const rotation_lerp_speed = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, rotation.lerp_speed }) catch "unknown";
    const rotation_lerp_speed_sentinel = sliceToSentinel(allocator, rotation_lerp_speed);
    Draw.text(allocator, font, rotation_lerp_speed_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(rotation_lerp_speed);
    allocator.free(rotation_lerp_speed_sentinel);

    label = "-- Camera Rotation Update From Mouse";
    const rotation_update_from_mouse = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (rotation.update_from_mouse) "true" else "false" }) catch "unknown";
    const rotation_update_from_mouse_sentinel = sliceToSentinel(allocator, rotation_update_from_mouse);
    Draw.text(allocator, font, rotation_update_from_mouse_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(rotation_update_from_mouse);
    allocator.free(rotation_update_from_mouse_sentinel);

    label = "-- Camera Rotation Update From Keyboard";
    const rotation_update_from_keyboard = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (rotation.update_from_keyboard) "true" else "false" }) catch "unknown";
    const rotation_update_from_keyboard_sentinel = sliceToSentinel(allocator, rotation_update_from_keyboard);
    Draw.text(allocator, font, rotation_update_from_keyboard_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(rotation_update_from_keyboard);
    allocator.free(rotation_update_from_keyboard_sentinel);

    label = "-- Camera Zoom Min";
    const zoom_min = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, zoom.min }) catch "unknown";
    const zoom_min_sentinel = sliceToSentinel(allocator, zoom_min);
    Draw.text(allocator, font, zoom_min_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(zoom_min);
    allocator.free(zoom_min_sentinel);

    label = "-- Camera Zoom Max";
    const zoom_max = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, zoom.max }) catch "unknown";
    const zoom_max_sentinel = sliceToSentinel(allocator, zoom_max);
    Draw.text(allocator, font, zoom_max_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(zoom_max);
    allocator.free(zoom_max_sentinel);

    label = "-- Camera Zoom Speed";
    const zoom_speed = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, zoom.speed }) catch "unknown";
    const zoom_speed_sentinel = sliceToSentinel(allocator, zoom_speed);
    Draw.text(allocator, font, zoom_speed_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(zoom_speed);
    allocator.free(zoom_speed_sentinel);

    label = "-- Camera Zoom Lerp Speed";
    const zoom_lerp_speed = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, zoom.lerp_speed }) catch "unknown";
    const zoom_lerp_speed_sentinel = sliceToSentinel(allocator, zoom_lerp_speed);
    Draw.text(allocator, font, zoom_lerp_speed_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(zoom_lerp_speed);
    allocator.free(zoom_lerp_speed_sentinel);

    label = "-- Camera Zoom Update from Mouse";
    const zoom_update_from_mouse = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (zoom.update_from_mouse) "true" else "false" }) catch "unknown";
    const zoom_update_from_mouse_sentinel = sliceToSentinel(allocator, zoom_update_from_mouse);
    Draw.text(allocator, font, zoom_update_from_mouse_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(zoom_update_from_mouse);
    allocator.free(zoom_update_from_mouse_sentinel);

    label = "-- Camera Zoom Update from Keyboard";
    const zoom_update_from_keyboard = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (zoom.update_from_keyboard) "true" else "false" }) catch "unknown";
    const zoom_update_from_keyboard_sentinel = sliceToSentinel(allocator, zoom_update_from_keyboard);
    Draw.text(allocator, font, zoom_update_from_keyboard_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(zoom_update_from_keyboard);
    allocator.free(zoom_update_from_keyboard_sentinel);

    label = "-- Camera RL Camera Offset";
    const rl_camera_offset = std.fmt.allocPrint(allocator, "{s}: {d}, {d}", .{ label, rl_camera.offset.x, rl_camera.offset.y }) catch "unknown";
    const rl_camera_offset_sentinel = sliceToSentinel(allocator, rl_camera_offset);
    Draw.text(allocator, font, rl_camera_offset_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(rl_camera_offset);
    allocator.free(rl_camera_offset_sentinel);

    label = "-- Camera RL Camera Target";
    const rl_camera_target = std.fmt.allocPrint(allocator, "{s}: {d}, {d}", .{ label, rl_camera.target.x, rl_camera.target.y }) catch "unknown";
    const rl_camera_target_sentinel = sliceToSentinel(allocator, rl_camera_target);
    Draw.text(allocator, font, rl_camera_target_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(rl_camera_target);
    allocator.free(rl_camera_target_sentinel);

    label = "-- Camera RL Camera Rotation";
    const rl_camera_rotation = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, rl_camera.rotation }) catch "unknown";
    const rl_camera_rotation_sentinel = sliceToSentinel(allocator, rl_camera_rotation);
    Draw.text(allocator, font, rl_camera_rotation_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(rl_camera_rotation);
    allocator.free(rl_camera_rotation_sentinel);

    label = "-- Camera RL Camera Zoom";
    const rl_camera_zoom = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, rl_camera.zoom }) catch "unknown";
    const rl_camera_zoom_sentinel = sliceToSentinel(allocator, rl_camera_zoom);
    Draw.text(allocator, font, rl_camera_zoom_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(rl_camera_zoom);
    allocator.free(rl_camera_zoom_sentinel);
}
