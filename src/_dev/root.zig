const std = @import("std");
const rl = @import("raylib");
const App = @import("../root.zig").App;
const Map = @import("../lib/map.zig").Map;
const Draw = @import("../lib/draw.zig").Draw;
const Timer = @import("../lib/timer.zig").Timer;
const Camera = @import("../lib/camera.zig").Camera;
const MainHub = @import("../lib/main_hub.zig").MainHub;
const MouseClick = @import("../lib/mouse.zig").MouseClick;
const KeyboardKey = @import("../lib/keyboard.zig").KeyboardKey;
const InputHandler = @import("../lib/input_handler.zig").InputHandler;
const getTextWidth = @import("../lib/utils.zig").getTextWidth;
const sliceToSentinel = @import("../lib/utils.zig").sliceToSentinel;

const init_pos_x: u8 = 32;
const init_pos_y: u8 = 32;

pub const Dev = struct {
    active_screen: ?u8 = null,
    frame_arena: std.heap.ArenaAllocator,
    keyboard_input_timer: Timer = Timer.init(0.5),

    pub fn deinit(self: *Dev) void {
        self.frame_arena.deinit();
    }

    pub fn draw(self: *Dev, app_ptr: *App) void {
        if (self.active_screen) |screen| {
            const background_rec = rl.Rectangle.init(0, 0, @as(f32, @floatFromInt(rl.getScreenWidth())), @as(f32, @floatFromInt(rl.getScreenHeight())));
            const background_color = rl.Color.black.alpha(0.8);
            rl.drawRectangleRec(background_rec, background_color);
            var pos = rl.Vector2.init(@as(f32, @floatFromInt(init_pos_x)), @as(f32, @floatFromInt(init_pos_y)));
            const font = app_ptr.*.font;
            const map_ptr = &app_ptr.*.map;
            const camera_ptr = &app_ptr.*.camera;
            const main_hub_ptr = &app_ptr.*.main_hub;
            const allocator = self.frame_arena.allocator();
            const input_handler_ptr = &app_ptr.*.input_handler;
            switch (screen) {
                0 => drawInitScreen(allocator, &pos, font),
                1 => drawInputHandlerScreen(allocator, &pos, input_handler_ptr, font),
                2 => drawCameraScreen(allocator, &pos, camera_ptr, font),
                3 => drawMapScreen(allocator, &pos, map_ptr, input_handler_ptr, camera_ptr, font),
                4 => drawMainHubScreen(allocator, &pos, main_hub_ptr, font),
                else => {},
            }
            const reset_frame_arena = self.frame_arena.reset(.retain_capacity);
            if (!reset_frame_arena) std.log.warn("Failed to retain developer overlay arena capacity", .{});
        }
    }

    fn drawCameraScreen(allocator: std.mem.Allocator, pos: *rl.Vector2, camera_ptr: *Camera, font: ?rl.Font) void {
        Draw.text(allocator, font, "Camera", pos.*, .{});
        pos.y += 48;
        const font_size: u8 = 24;
        const zoom = camera_ptr.*.zoom;
        const rl_camera = camera_ptr.*.rl_camera;
        const movement = camera_ptr.*.movement;
        const rotation = camera_ptr.*.rotation;
        var label: []const u8 = "-- Camera Snap to Map";
        const snap_to_map = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (camera_ptr.*.snap_to_map) "Enabled" else "Disabled" }) catch "unknown";
        const snap_to_map_sentinel = sliceToSentinel(allocator, snap_to_map);
        Draw.text(allocator, font, snap_to_map_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(snap_to_map);
        allocator.free(snap_to_map_sentinel);

        label = "-- Camera State";
        const camera_state = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, camera_ptr.*.state.toSlice(.{}) }) catch "unknown";
        const camera_state_sentinel = sliceToSentinel(allocator, camera_state);
        Draw.text(allocator, font, camera_state_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(camera_state);
        allocator.free(camera_state_sentinel);

        label = "-- Camera Movement Speed";
        const movement_speed = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, movement.speed }) catch "unknown";
        const movement_speed_sentinel = sliceToSentinel(allocator, movement_speed);
        Draw.text(allocator, font, movement_speed_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(movement_speed);
        allocator.free(movement_speed_sentinel);

        label = "-- Camera Movement Target";
        const movement_target = std.fmt.allocPrint(allocator, "{s}: {d}, {d}", .{ label, movement.target.x, movement.target.y }) catch "unknown";
        const movement_target_sentinel = sliceToSentinel(allocator, movement_target);
        Draw.text(allocator, font, movement_target_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(movement_target);
        allocator.free(movement_target_sentinel);

        label = "-- Camera Movement Lerp Speed";
        const movement_lerp_speed = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, movement.lerp_speed }) catch "unknown";
        const movement_lerp_speed_sentinel = sliceToSentinel(allocator, movement_lerp_speed);
        Draw.text(allocator, font, movement_lerp_speed_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(movement_lerp_speed);
        allocator.free(movement_lerp_speed_sentinel);

        label = "-- Camera Movement Mouse Pan Start";
        const movement_mouse_pan_start = std.fmt.allocPrint(allocator, "{s}: {d}, {d}", .{ label, movement.mouse_pan_start.x, movement.mouse_pan_start.y }) catch "unknown";
        const movement_mouse_pan_start_sentinel = sliceToSentinel(allocator, movement_mouse_pan_start);
        Draw.text(allocator, font, movement_mouse_pan_start_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(movement_mouse_pan_start);
        allocator.free(movement_mouse_pan_start_sentinel);

        label = "-- Camera Movement Mouse Pan Target";
        const movement_mouse_pan_target = std.fmt.allocPrint(allocator, "{s}: {d}, {d}", .{ label, movement.mouse_pan_target.x, movement.mouse_pan_target.y }) catch "unknown";
        const movement_mouse_pan_target_sentinel = sliceToSentinel(allocator, movement_mouse_pan_target);
        Draw.text(allocator, font, movement_mouse_pan_target_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(movement_mouse_pan_target);
        allocator.free(movement_mouse_pan_target_sentinel);

        label = "-- Camera Movement Mouse Pan Active";
        const movement_mouse_pan_active = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (movement.mouse_pan_active) "true" else "false" }) catch "unknown";
        const movement_mouse_pan_active_sentinel = sliceToSentinel(allocator, movement_mouse_pan_active);
        Draw.text(allocator, font, movement_mouse_pan_active_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(movement_mouse_pan_active);
        allocator.free(movement_mouse_pan_active_sentinel);

        label = "-- Camera Movement Update From Mouse";
        const movement_update_from_mouse = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (movement.update_from_mouse) "true" else "false" }) catch "unknown";
        const movement_update_from_mouse_sentinel = sliceToSentinel(allocator, movement_update_from_mouse);
        Draw.text(allocator, font, movement_update_from_mouse_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(movement_update_from_mouse);
        allocator.free(movement_update_from_mouse_sentinel);

        label = "-- Camera Movement Update From Click";
        const movement_update_from_click = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (movement.update_from_click) "true" else "false" }) catch "unknown";
        const movement_update_from_click_sentinel = sliceToSentinel(allocator, movement_update_from_click);
        Draw.text(allocator, font, movement_update_from_click_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(movement_update_from_click);
        allocator.free(movement_update_from_click_sentinel);

        label = "-- Camera Movement Update From Keyboard";
        const movement_update_from_keyboard = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (movement.update_from_keyboard) "true" else "false" }) catch "unknown";
        const movement_update_from_keyboard_sentinel = sliceToSentinel(allocator, movement_update_from_keyboard);
        Draw.text(allocator, font, movement_update_from_keyboard_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(movement_update_from_keyboard);
        allocator.free(movement_update_from_keyboard_sentinel);

        label = "-- Camera Rotation Speed";
        const rotation_speed = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, rotation.speed }) catch "unknown";
        const rotation_speed_sentinel = sliceToSentinel(allocator, rotation_speed);
        Draw.text(allocator, font, rotation_speed_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(rotation_speed);
        allocator.free(rotation_speed_sentinel);

        label = "-- Camera Rotation Target";
        const rotation_target = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, rotation.target }) catch "unknown";
        const rotation_target_sentinel = sliceToSentinel(allocator, rotation_target);
        Draw.text(allocator, font, rotation_target_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(rotation_target);
        allocator.free(rotation_target_sentinel);

        label = "-- Camera Rotation Lerp Speed";
        const rotation_lerp_speed = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, rotation.lerp_speed }) catch "unknown";
        const rotation_lerp_speed_sentinel = sliceToSentinel(allocator, rotation_lerp_speed);
        Draw.text(allocator, font, rotation_lerp_speed_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(rotation_lerp_speed);
        allocator.free(rotation_lerp_speed_sentinel);

        label = "-- Camera Rotation Update From Mouse";
        const rotation_update_from_mouse = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (rotation.update_from_mouse) "true" else "false" }) catch "unknown";
        const rotation_update_from_mouse_sentinel = sliceToSentinel(allocator, rotation_update_from_mouse);
        Draw.text(allocator, font, rotation_update_from_mouse_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(rotation_update_from_mouse);
        allocator.free(rotation_update_from_mouse_sentinel);

        label = "-- Camera Rotation Update From Keyboard";
        const rotation_update_from_keyboard = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (rotation.update_from_keyboard) "true" else "false" }) catch "unknown";
        const rotation_update_from_keyboard_sentinel = sliceToSentinel(allocator, rotation_update_from_keyboard);
        Draw.text(allocator, font, rotation_update_from_keyboard_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(rotation_update_from_keyboard);
        allocator.free(rotation_update_from_keyboard_sentinel);

        label = "-- Camera Zoom Min";
        const zoom_min = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, zoom.min }) catch "unknown";
        const zoom_min_sentinel = sliceToSentinel(allocator, zoom_min);
        Draw.text(allocator, font, zoom_min_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(zoom_min);
        allocator.free(zoom_min_sentinel);

        label = "-- Camera Zoom Max";
        const zoom_max = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, zoom.max }) catch "unknown";
        const zoom_max_sentinel = sliceToSentinel(allocator, zoom_max);
        Draw.text(allocator, font, zoom_max_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(zoom_max);
        allocator.free(zoom_max_sentinel);

        label = "-- Camera Zoom Speed";
        const zoom_speed = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, zoom.speed }) catch "unknown";
        const zoom_speed_sentinel = sliceToSentinel(allocator, zoom_speed);
        Draw.text(allocator, font, zoom_speed_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(zoom_speed);
        allocator.free(zoom_speed_sentinel);

        label = "-- Camera Zoom Lerp Speed";
        const zoom_lerp_speed = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, zoom.lerp_speed }) catch "unknown";
        const zoom_lerp_speed_sentinel = sliceToSentinel(allocator, zoom_lerp_speed);
        Draw.text(allocator, font, zoom_lerp_speed_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(zoom_lerp_speed);
        allocator.free(zoom_lerp_speed_sentinel);

        label = "-- Camera Zoom Update from Mouse";
        const zoom_update_from_mouse = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (zoom.update_from_mouse) "true" else "false" }) catch "unknown";
        const zoom_update_from_mouse_sentinel = sliceToSentinel(allocator, zoom_update_from_mouse);
        Draw.text(allocator, font, zoom_update_from_mouse_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(zoom_update_from_mouse);
        allocator.free(zoom_update_from_mouse_sentinel);

        label = "-- Camera Zoom Update from Keyboard";
        const zoom_update_from_keyboard = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (zoom.update_from_keyboard) "true" else "false" }) catch "unknown";
        const zoom_update_from_keyboard_sentinel = sliceToSentinel(allocator, zoom_update_from_keyboard);
        Draw.text(allocator, font, zoom_update_from_keyboard_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(zoom_update_from_keyboard);
        allocator.free(zoom_update_from_keyboard_sentinel);

        label = "-- Camera RL Camera Offset";
        const rl_camera_offset = std.fmt.allocPrint(allocator, "{s}: {d}, {d}", .{ label, rl_camera.offset.x, rl_camera.offset.y }) catch "unknown";
        const rl_camera_offset_sentinel = sliceToSentinel(allocator, rl_camera_offset);
        Draw.text(allocator, font, rl_camera_offset_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(rl_camera_offset);
        allocator.free(rl_camera_offset_sentinel);

        label = "-- Camera RL Camera Target";
        const rl_camera_target = std.fmt.allocPrint(allocator, "{s}: {d}, {d}", .{ label, rl_camera.target.x, rl_camera.target.y }) catch "unknown";
        const rl_camera_target_sentinel = sliceToSentinel(allocator, rl_camera_target);
        Draw.text(allocator, font, rl_camera_target_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(rl_camera_target);
        allocator.free(rl_camera_target_sentinel);

        label = "-- Camera RL Camera Rotation";
        const rl_camera_rotation = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, rl_camera.rotation }) catch "unknown";
        const rl_camera_rotation_sentinel = sliceToSentinel(allocator, rl_camera_rotation);
        Draw.text(allocator, font, rl_camera_rotation_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(rl_camera_rotation);
        allocator.free(rl_camera_rotation_sentinel);

        label = "-- Camera RL Camera Zoom";
        const rl_camera_zoom = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, rl_camera.zoom }) catch "unknown";
        const rl_camera_zoom_sentinel = sliceToSentinel(allocator, rl_camera_zoom);
        Draw.text(allocator, font, rl_camera_zoom_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(rl_camera_zoom);
        allocator.free(rl_camera_zoom_sentinel);
    }

    fn drawInitScreen(allocator: std.mem.Allocator, pos: *rl.Vector2, font: ?rl.Font) void {
        Draw.text(allocator, font, "Developer Screen", pos.*, .{});
        pos.y += 48;
        const font_size: u8 = 24;
        const fps_slice = std.fmt.allocPrint(allocator, "-- FPS: {}", .{rl.getFPS()}) catch "FPS: unknown";
        defer allocator.free(fps_slice);
        Draw.text(allocator, font, fps_slice, pos.*, .{ .font_size = font_size });
    }

    fn drawInputHandlerScreen(allocator: std.mem.Allocator, pos: *rl.Vector2, input_handler_ptr: *InputHandler, font: ?rl.Font) void {
        Draw.text(allocator, font, "Input Handler", pos.*, .{});
        pos.y += 48;
        const font_size: u8 = 24;
        const mouse = input_handler_ptr.*.mouse;
        var kb = input_handler_ptr.*.keyboard;
        const space_width = getTextWidth(allocator, font, " ", font_size);

        var active_key_count: usize = 0;
        var label: []const u8 = "-- Keyboard Active Keys:";
        Draw.text(allocator, font, label, pos.*, .{ .font_size = font_size });
        pos.x += getTextWidth(allocator, font, label, font_size) + space_width;
        for (KeyboardKey.arr()) |key| {
            if (kb.active_keys.get(key) != null) {
                const key_name = key.toSlice(.{});
                const key_name_sentinel = sliceToSentinel(allocator, key_name);
                Draw.text(allocator, font, key_name_sentinel, pos.*, .{ .font_size = font_size });
                active_key_count += 1;
                allocator.free(key_name_sentinel);
                pos.x += getTextWidth(allocator, font, key_name, font_size) + space_width;
            }
        }
        if (active_key_count == 0) Draw.text(allocator, font, "None", pos.*, .{ .font_size = font_size });
        pos.y += 32;
        pos.x = @as(f32, @floatFromInt(init_pos_x));

        label = "-- Keyboard Most Recent Key:";
        Draw.text(allocator, font, label, pos.*, .{ .font_size = font_size });
        pos.x += getTextWidth(allocator, font, label, font_size) + space_width;
        const most_recent_key = kb.mostRecentlyPressedKey();
        if (most_recent_key) |key| {
            const key_name = key.toSlice(.{});
            const key_name_sentinel = sliceToSentinel(allocator, key_name);
            Draw.text(allocator, font, key_name_sentinel, pos.*, .{ .font_size = font_size });
            allocator.free(key_name_sentinel);
            pos.x += getTextWidth(allocator, font, key_name, font_size) + space_width;
        } else Draw.text(allocator, font, "None", pos.*, .{ .font_size = font_size });
        pos.y += 32;
        pos.x = @as(f32, @floatFromInt(init_pos_x));

        label = "-- Mouse Active Buttons:";
        var active_button_count: usize = 0;
        Draw.text(allocator, font, label, pos.*, .{ .font_size = font_size });
        pos.x += getTextWidth(allocator, font, label, font_size) + space_width;
        for (MouseClick.arr()) |button| {
            if (mouse.active_clicks.get(button) != null) {
                const click_name = button.toSlice(.{});
                const click_name_sentinel = sliceToSentinel(allocator, click_name);
                Draw.text(allocator, font, click_name_sentinel, pos.*, .{ .font_size = font_size });
                active_button_count += 1;
                allocator.free(click_name_sentinel);
                pos.x += getTextWidth(allocator, font, click_name, font_size) + space_width;
            }
        }
        if (active_button_count == 0) Draw.text(allocator, font, "None", pos.*, .{ .font_size = font_size });
        pos.y += 32;
        pos.x = @as(f32, @floatFromInt(init_pos_x));

        label = "-- Mouse Cursor:";
        const mouse_cursor_text = std.fmt.allocPrint(allocator, "{s} {s}", .{ label, mouse.cursor.toSlice(.{}) }) catch "unknown";
        const mouse_cursor_sentinel = sliceToSentinel(allocator, mouse_cursor_text);
        Draw.text(allocator, font, mouse_cursor_sentinel, pos.*, .{ .font_size = font_size });
        allocator.free(mouse_cursor_text);
        allocator.free(mouse_cursor_sentinel);
        pos.y += 32;
        pos.x = @as(f32, @floatFromInt(init_pos_x));

        label = "-- Mouse Position:";
        const mouse_pos_text = std.fmt.allocPrint(allocator, "{s} {d}, {d}", .{ label, mouse.pos.x, mouse.pos.y }) catch "unknown";
        const mouse_pos_sentinel = sliceToSentinel(allocator, mouse_pos_text);
        Draw.text(allocator, font, mouse_pos_sentinel, pos.*, .{ .font_size = font_size });
        allocator.free(mouse_pos_text);
        allocator.free(mouse_pos_sentinel);
        pos.y += 32;
        pos.x = @as(f32, @floatFromInt(init_pos_x));

        label = "-- Mouse Scroll:";
        const mouse_scroll_text = std.fmt.allocPrint(allocator, "{s} {d}, {d}", .{ label, mouse.scroll.x, mouse.scroll.y }) catch "unknown";
        const mouse_scroll_sentinel = sliceToSentinel(allocator, mouse_scroll_text);
        Draw.text(allocator, font, mouse_scroll_sentinel, pos.*, .{ .font_size = font_size });
        allocator.free(mouse_scroll_text);
        allocator.free(mouse_scroll_sentinel);
    }

    fn drawMainHubScreen(allocator: std.mem.Allocator, pos: *rl.Vector2, main_hub_ptr: *MainHub, font: ?rl.Font) void {
        Draw.text(allocator, font, "Main Hub", pos.*, .{});
        pos.y += 48;
        const font_size: u8 = 24;
        var label: []const u8 = "-- Main Hub Mouse Over";
        const mouse_over = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (main_hub_ptr.*.mouse_over) "true" else "false" }) catch "unknown";
        const mouse_over_sentinel = sliceToSentinel(allocator, mouse_over);
        Draw.text(allocator, font, mouse_over_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(mouse_over);
        allocator.free(mouse_over_sentinel);

        label = "-- Main Hub Placement";
        var placement = main_hub_ptr.*.placement;
        const placement_slice = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, placement.toSlice(.{}) }) catch "unknown";
        const placement_sentinel = sliceToSentinel(allocator, placement_slice);
        Draw.text(allocator, font, placement_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(placement_slice);
        allocator.free(placement_sentinel);

        label = "-- Main Hub Content Rectangle";
        const content_rec = main_hub_ptr.*.content_rec;
        const content_rec_slice = std.fmt.allocPrint(allocator, "{s}: ({d}, {d}, {d}, {d})", .{ label, content_rec.x, content_rec.y, content_rec.width, content_rec.height }) catch "unknown";
        const content_rec_sentinel = sliceToSentinel(allocator, content_rec_slice);
        Draw.text(allocator, font, content_rec_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(content_rec_slice);
        allocator.free(content_rec_sentinel);

        label = "-- Main Hub Background Rectangle";
        const background_rec = main_hub_ptr.*.background_rec;
        const background_rec_slice = std.fmt.allocPrint(allocator, "{s}: ({d}, {d}, {d}, {d})", .{ label, background_rec.x, background_rec.y, background_rec.width, background_rec.height }) catch "unknown";
        const background_rec_sentinel = sliceToSentinel(allocator, background_rec_slice);
        Draw.text(allocator, font, background_rec_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(background_rec_slice);
        allocator.free(background_rec_sentinel);
    }

    fn drawMapScreen(allocator: std.mem.Allocator, pos: *rl.Vector2, map_ptr: *Map, input_handler_ptr: *InputHandler, camera_ptr: *Camera, font: ?rl.Font) void {
        Draw.text(allocator, font, "Map", pos.*, .{});
        pos.y += 48;
        const font_size: u8 = 24;
        var label: []const u8 = "-- Map Tile Count X";
        const tile_count_x = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, map_ptr.*.tile_count_x }) catch "unknown";
        const tile_count_x_sentinel = sliceToSentinel(allocator, tile_count_x);
        Draw.text(allocator, font, tile_count_x_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(tile_count_x);
        allocator.free(tile_count_x_sentinel);

        label = "-- Map Tile Count Y";
        const tile_count_y = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, map_ptr.*.tile_count_y }) catch "unknown";
        const tile_count_y_sentinel = sliceToSentinel(allocator, tile_count_y);
        Draw.text(allocator, font, tile_count_y_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(tile_count_y);
        allocator.free(tile_count_y_sentinel);

        label = "-- Map Initial Tile Focus";
        const init_tile_focus = std.fmt.allocPrint(allocator, "{s}: ({d}, {d})", .{ label, map_ptr.*.init_tile_focus.x, map_ptr.*.init_tile_focus.y }) catch "unknown";
        const init_tile_focus_sentinel = sliceToSentinel(allocator, init_tile_focus);
        Draw.text(allocator, font, init_tile_focus_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(init_tile_focus);
        allocator.free(init_tile_focus_sentinel);

        label = "-- Map Centre";
        const centre = map_ptr.*.getMapCentre();
        const map_centre = std.fmt.allocPrint(allocator, "{s}: ({d}, {d})", .{ label, centre.x, centre.y }) catch "unknown";
        const map_centre_sentinel = sliceToSentinel(allocator, map_centre);
        Draw.text(allocator, font, map_centre_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(map_centre);
        allocator.free(map_centre_sentinel);

        label = "-- Map Rec";
        const rec = map_ptr.*.getMapRec(.{});
        const map_rec = std.fmt.allocPrint(allocator, "{s}: ({d}, {d}, {d}, {d})", .{ label, rec.x, rec.y, rec.width, rec.height }) catch "unknown";
        const map_rec_sentinel = sliceToSentinel(allocator, map_rec);
        Draw.text(allocator, font, map_rec_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(map_rec);
        allocator.free(map_rec_sentinel);

        label = "-- Map Hovered Tile";
        const hovered_tile = if (map_ptr.*.hovered_tile) |tile| std.fmt.allocPrint(allocator, "{s}: ({d}, {d})", .{ label, tile.x, tile.y }) catch "unknown" else std.fmt.allocPrint(allocator, "{s}: null", .{label}) catch "unknown";
        const hovered_tile_sentinel = sliceToSentinel(allocator, hovered_tile);
        Draw.text(allocator, font, hovered_tile_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(hovered_tile);
        allocator.free(hovered_tile_sentinel);

        label = "-- Map Mouse Position";
        const world_pos = input_handler_ptr.*.mouse.getMouseWorldPos(camera_ptr.*.rl_camera);
        const mouse_pos = std.fmt.allocPrint(allocator, "{s}: ({d}, {d})", .{ label, world_pos.x, world_pos.y }) catch "unknown";
        const mouse_pos_sentinel = sliceToSentinel(allocator, mouse_pos);
        Draw.text(allocator, font, mouse_pos_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(mouse_pos);
        allocator.free(mouse_pos_sentinel);

        label = "-- Map Selection Dragging";
        const selection_dragging = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (map_ptr.*.selection.dragging) "true" else "false" }) catch "unknown";
        const selection_dragging_sentinel = sliceToSentinel(allocator, selection_dragging);
        Draw.text(allocator, font, selection_dragging_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(selection_dragging);
        allocator.free(selection_dragging_sentinel);

        label = "-- Map Selection Start";
        const selection_start = if (map_ptr.*.selection.start) |tile| std.fmt.allocPrint(allocator, "{s}: ({d}, {d})", .{ label, tile.x, tile.y }) catch "unknown" else std.fmt.allocPrint(allocator, "{s}: null", .{label}) catch "unknown";
        const selection_start_sentinel = sliceToSentinel(allocator, selection_start);
        Draw.text(allocator, font, selection_start_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(selection_start);
        allocator.free(selection_start_sentinel);

        label = "-- Map Selection Start Screen";
        const selection_start_screen = std.fmt.allocPrint(allocator, "{s}: ({d}, {d})", .{ label, map_ptr.*.selection.start_screen.x, map_ptr.*.selection.start_screen.y }) catch "unknown";
        const selection_start_screen_sentinel = sliceToSentinel(allocator, selection_start_screen);
        Draw.text(allocator, font, selection_start_screen_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(selection_start_screen);
        allocator.free(selection_start_screen_sentinel);

        label = "-- Map Selection Start Tile";
        const selection_start_tile = if (map_ptr.*.selection.start_tile) |tile| std.fmt.allocPrint(allocator, "{s}: ({d}, {d})", .{ label, tile.x, tile.y }) catch "unknown" else std.fmt.allocPrint(allocator, "{s}: null", .{label}) catch "unknown";
        const selection_start_tile_sentinel = sliceToSentinel(allocator, selection_start_tile);
        Draw.text(allocator, font, selection_start_tile_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(selection_start_tile);
        allocator.free(selection_start_tile_sentinel);

        label = "-- Map Selection End";
        const selection_end = std.fmt.allocPrint(allocator, "{s}: ({d}, {d})", .{ label, map_ptr.*.selection.end.x, map_ptr.*.selection.end.y }) catch "unknown";
        const selection_end_sentinel = sliceToSentinel(allocator, selection_end);
        Draw.text(allocator, font, selection_end_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(selection_end);
        allocator.free(selection_end_sentinel);

        label = "-- Map Selection Rec";
        const selection_rec = if (map_ptr.*.selection.getWorldSelectionRec(camera_ptr.*.rl_camera)) |s_rec| std.fmt.allocPrint(allocator, "{s}: ({d}, {d}, {d}, {d})", .{ label, s_rec.x, s_rec.y, s_rec.width, s_rec.height }) catch "unknown" else std.fmt.allocPrint(allocator, "{s}: null", .{label}) catch "unknown";
        const selection_rec_sentinel = sliceToSentinel(allocator, selection_rec);
        Draw.text(allocator, font, selection_rec_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(selection_rec);
        allocator.free(selection_rec_sentinel);

        label = "-- Map Selection Preview Tiles";
        const selection_preview = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, map_ptr.*.selection.preview.items.len }) catch "unknown";
        const selection_preview_sentinel = sliceToSentinel(allocator, selection_preview);
        Draw.text(allocator, font, selection_preview_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(selection_preview);
        allocator.free(selection_preview_sentinel);

        label = "-- Map Selection Selected Tiles";
        const selection_selected = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, map_ptr.*.selection.selected_tiles.items.len }) catch "unknown";
        const selection_selected_sentinel = sliceToSentinel(allocator, selection_selected);
        Draw.text(allocator, font, selection_selected_sentinel, pos.*, .{ .font_size = font_size });
        pos.y += 32;
        allocator.free(selection_selected);
        allocator.free(selection_selected_sentinel);
    }

    pub fn init(allocator: std.mem.Allocator) Dev {
        return Dev{ .frame_arena = std.heap.ArenaAllocator.init(allocator) };
    }

    pub fn update(self: *Dev, app: *App) void {
        self.keyboard_input_timer.update(rl.getFrameTime());
        if (self.keyboard_input_timer.state == .Running) return;
        var kb = app.*.input_handler.keyboard;
        if (self.active_screen != null) {
            if (kb.activeKeysInclude(&.{.Escape}, .{})) {
                self.active_screen = null;
                return;
            }
            if (kb.activeKeysInclude(&.{ .LeftControl, .Zero }, .{ .filter = .And })) self.active_screen = 0;
            if (kb.activeKeysInclude(&.{ .LeftControl, .One }, .{ .filter = .And })) self.active_screen = 1;
            if (kb.activeKeysInclude(&.{ .LeftControl, .Two }, .{ .filter = .And })) self.active_screen = 2;
            if (kb.activeKeysInclude(&.{ .LeftControl, .Three }, .{ .filter = .And })) self.active_screen = 3;
            if (kb.activeKeysInclude(&.{ .LeftControl, .Four }, .{ .filter = .And })) self.active_screen = 4;
            if (kb.activeKeysInclude(&.{ .LeftControl, .Five }, .{ .filter = .And })) self.active_screen = 5;
            if (kb.activeKeysInclude(&.{ .LeftControl, .Six }, .{ .filter = .And })) self.active_screen = 6;
            if (kb.activeKeysInclude(&.{ .LeftControl, .Seven }, .{ .filter = .And })) self.active_screen = 7;
            if (kb.activeKeysInclude(&.{ .LeftControl, .Eight }, .{ .filter = .And })) self.active_screen = 8;
            if (kb.activeKeysInclude(&.{ .LeftControl, .Nine }, .{ .filter = .And })) self.active_screen = 9;
            if (kb.activeKeysInclude(&.{.LeftControl}, .{})) {
                if (kb.activeKeysInclude(&.{ .One, .Two, .Three }, .{})) return self.keyboard_input_timer.start();
            }
        } else {
            // Ctrl+D key combination opens the developer screen
            if (kb.activeKeysInclude(&.{ .LeftControl, .D }, .{ .filter = .And })) {
                self.active_screen = 0;
                self.keyboard_input_timer.start();
                return;
            }
        }
    }
};
