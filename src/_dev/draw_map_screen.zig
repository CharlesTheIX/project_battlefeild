const std = @import("std");
const rl = @import("raylib");
const Draw = @import("../lib/draw.zig").Draw;
const Map = @import("../lib/map_comps/map.zig").Map;
const Camera = @import("../lib/camera_comps/camera.zig").Camera;
const InputHandler = @import("../lib/input_comps/input_handler.zig").InputHandler;
const sliceToSentinel = @import("../lib/utils.zig").sliceToSentinel;

pub fn drawMapScreen(allocator: std.mem.Allocator, pos_ptr: *rl.Vector2, map_ptr: *Map, input_handler_ptr: *InputHandler, camera_ptr: *Camera, font: ?rl.Font) void {
    Draw.text(allocator, font, "Map", pos_ptr, .{});
    pos_ptr.*.y += 48;
    const font_size: u8 = 24;
    var label: []const u8 = "-- Map Tile Count X";
    const tile_count_x = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, map_ptr.*.tile_count_x }) catch "unknown";
    const tile_count_x_sentinel = sliceToSentinel(allocator, tile_count_x);
    Draw.text(allocator, font, tile_count_x_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(tile_count_x);
    allocator.free(tile_count_x_sentinel);

    label = "-- Map Tile Count Y";
    const tile_count_y = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, map_ptr.*.tile_count_y }) catch "unknown";
    const tile_count_y_sentinel = sliceToSentinel(allocator, tile_count_y);
    Draw.text(allocator, font, tile_count_y_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(tile_count_y);
    allocator.free(tile_count_y_sentinel);

    label = "-- Map Initial Tile Focus";
    const init_tile_focus = std.fmt.allocPrint(allocator, "{s}: ({d}, {d})", .{ label, map_ptr.*.init_tile_focus.x, map_ptr.*.init_tile_focus.y }) catch "unknown";
    const init_tile_focus_sentinel = sliceToSentinel(allocator, init_tile_focus);
    Draw.text(allocator, font, init_tile_focus_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(init_tile_focus);
    allocator.free(init_tile_focus_sentinel);

    label = "-- Map Centre";
    const centre = map_ptr.*.getMapCentre();
    const map_centre = std.fmt.allocPrint(allocator, "{s}: ({d}, {d})", .{ label, centre.x, centre.y }) catch "unknown";
    const map_centre_sentinel = sliceToSentinel(allocator, map_centre);
    Draw.text(allocator, font, map_centre_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(map_centre);
    allocator.free(map_centre_sentinel);

    label = "-- Map Rec";
    const rec = map_ptr.*.getMapRec(.{});
    const map_rec = std.fmt.allocPrint(allocator, "{s}: ({d}, {d}, {d}, {d})", .{ label, rec.x, rec.y, rec.width, rec.height }) catch "unknown";
    const map_rec_sentinel = sliceToSentinel(allocator, map_rec);
    Draw.text(allocator, font, map_rec_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(map_rec);
    allocator.free(map_rec_sentinel);

    label = "-- Map Hovered Tile";
    const hovered_tile = if (map_ptr.*.hovered_tile) |tile| std.fmt.allocPrint(allocator, "{s}: ({d}, {d})", .{ label, tile.x, tile.y }) catch "unknown" else std.fmt.allocPrint(allocator, "{s}: null", .{label}) catch "unknown";
    const hovered_tile_sentinel = sliceToSentinel(allocator, hovered_tile);
    Draw.text(allocator, font, hovered_tile_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(hovered_tile);
    allocator.free(hovered_tile_sentinel);

    label = "-- Map Mouse Position";
    const world_pos = input_handler_ptr.*.mouse.getMouseWorldPos(camera_ptr.*.rl_camera);
    const mouse_pos = std.fmt.allocPrint(allocator, "{s}: ({d}, {d})", .{ label, world_pos.x, world_pos.y }) catch "unknown";
    const mouse_pos_sentinel = sliceToSentinel(allocator, mouse_pos);
    Draw.text(allocator, font, mouse_pos_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(mouse_pos);
    allocator.free(mouse_pos_sentinel);

    label = "-- Map Selection Dragging";
    const selection_dragging = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (map_ptr.*.selection.dragging) "true" else "false" }) catch "unknown";
    const selection_dragging_sentinel = sliceToSentinel(allocator, selection_dragging);
    Draw.text(allocator, font, selection_dragging_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(selection_dragging);
    allocator.free(selection_dragging_sentinel);

    label = "-- Map Selection Start";
    const selection_start = if (map_ptr.*.selection.start) |tile| std.fmt.allocPrint(allocator, "{s}: ({d}, {d})", .{ label, tile.x, tile.y }) catch "unknown" else std.fmt.allocPrint(allocator, "{s}: null", .{label}) catch "unknown";
    const selection_start_sentinel = sliceToSentinel(allocator, selection_start);
    Draw.text(allocator, font, selection_start_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(selection_start);
    allocator.free(selection_start_sentinel);

    label = "-- Map Selection Start Screen";
    const selection_start_screen = std.fmt.allocPrint(allocator, "{s}: ({d}, {d})", .{ label, map_ptr.*.selection.start_screen.x, map_ptr.*.selection.start_screen.y }) catch "unknown";
    const selection_start_screen_sentinel = sliceToSentinel(allocator, selection_start_screen);
    Draw.text(allocator, font, selection_start_screen_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(selection_start_screen);
    allocator.free(selection_start_screen_sentinel);

    label = "-- Map Selection Start Tile";
    const selection_start_tile = if (map_ptr.*.selection.start_tile) |tile| std.fmt.allocPrint(allocator, "{s}: ({d}, {d})", .{ label, tile.x, tile.y }) catch "unknown" else std.fmt.allocPrint(allocator, "{s}: null", .{label}) catch "unknown";
    const selection_start_tile_sentinel = sliceToSentinel(allocator, selection_start_tile);
    Draw.text(allocator, font, selection_start_tile_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(selection_start_tile);
    allocator.free(selection_start_tile_sentinel);

    label = "-- Map Selection End";
    const selection_end = std.fmt.allocPrint(allocator, "{s}: ({d}, {d})", .{ label, map_ptr.*.selection.end.x, map_ptr.*.selection.end.y }) catch "unknown";
    const selection_end_sentinel = sliceToSentinel(allocator, selection_end);
    Draw.text(allocator, font, selection_end_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(selection_end);
    allocator.free(selection_end_sentinel);

    label = "-- Map Selection Rec";
    const selection_rec = if (map_ptr.*.selection.getWorldSelectionRec(camera_ptr.*.rl_camera)) |s_rec| std.fmt.allocPrint(allocator, "{s}: ({d}, {d}, {d}, {d})", .{ label, s_rec.x, s_rec.y, s_rec.width, s_rec.height }) catch "unknown" else std.fmt.allocPrint(allocator, "{s}: null", .{label}) catch "unknown";
    const selection_rec_sentinel = sliceToSentinel(allocator, selection_rec);
    Draw.text(allocator, font, selection_rec_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(selection_rec);
    allocator.free(selection_rec_sentinel);

    label = "-- Map Selection Preview Tiles";
    const selection_preview = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, map_ptr.*.selection.preview.items.len }) catch "unknown";
    const selection_preview_sentinel = sliceToSentinel(allocator, selection_preview);
    Draw.text(allocator, font, selection_preview_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(selection_preview);
    allocator.free(selection_preview_sentinel);

    label = "-- Map Selection Selected Tiles";
    const selection_selected = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, map_ptr.*.selection.selected_tiles.items.len }) catch "unknown";
    const selection_selected_sentinel = sliceToSentinel(allocator, selection_selected);
    Draw.text(allocator, font, selection_selected_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(selection_selected);
    allocator.free(selection_selected_sentinel);
}
