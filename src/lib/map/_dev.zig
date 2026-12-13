const std = @import("std");
const rl = @import("raylib");
const utils = @import("utils.zig");
const Map = @import("root.zig").Map;
const Draw = @import("../draw.zig").Draw;
const MiniMap = @import("lib/mini_map.zig").MiniMap;

const DrawMapDetailsOpts = struct { font: ?rl.Font = null, font_size: u8 = 16, color: rl.Color = rl.Color.black };
pub fn drawMapDetails(map_ptr: *Map, pos_ptr: *rl.Vector2, allocator: std.mem.Allocator, opts: DrawMapDetailsOpts) void {
    const font = opts.font;
    const color = opts.color;
    const font_size = opts.font_size;
    const font_size_f32 = @as(f32, @floatFromInt(opts.font_size));
    Draw.text(allocator, font, "Map Details", pos_ptr, .{ .font_size = font_size * 2, .color = color });
    pos_ptr.*.y += font_size_f32 * 2;

    var label = std.fmt.allocPrint(allocator, "-- Map Name: {s}", .{map_ptr.*.map_name}) catch "-- Map Name: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Map Tile Counts: ({d}, {d})", .{ map_ptr.*.tile_count_x, map_ptr.*.tile_count_y }) catch "-- Map Tile Counts: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Map Type: {s}", .{map_ptr.*.map_type.toSlice(.{})}) catch "-- Map Type: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    const map_hovered_tile = map_ptr.*.hovered_tile;
    if (map_hovered_tile) |hovered_tile| {
        label = std.fmt.allocPrint(allocator, "-- Map Hovered Tile: ({d}, {d})", .{ hovered_tile.x, hovered_tile.y }) catch "-- Map Hovered Tile: Unknown";
    } else label = std.fmt.allocPrint(allocator, "-- Map Hovered Tile: null", .{}) catch "-- Map Hovered Tile: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Map Init Tile Focus: ({d}, {d})", .{ map_ptr.*.init_tile_focus.x, map_ptr.*.init_tile_focus.y }) catch "-- Map Init Tile Focus: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    const map_building_preview = map_ptr.*.building_preview;
    if (map_building_preview) |building_preview| {
        const tile = building_preview.tile();
        label = std.fmt.allocPrint(allocator, "-- Map Building Preview Tile: ({d}, {d})", .{ tile.x, tile.y }) catch "-- Map Building Preview Tile: Unknown";
    } else label = std.fmt.allocPrint(allocator, "-- Map Building Preview Tile: null", .{}) catch "-- Map Building Preview Tile: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    if (map_building_preview) |building_preview| {
        const dimensions = building_preview.dimensions();
        label = std.fmt.allocPrint(allocator, "-- Map Building Preview Dimensions: ({d}, {d})", .{ dimensions[0], dimensions[1] }) catch "-- Map Building Preview Dimensions: Unknown";
    } else label = std.fmt.allocPrint(allocator, "-- Map Building Preview Dimensions: null", .{}) catch "-- Map Building Preview Dimensions: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Map Building Preview Valid: {s}", .{if (map_ptr.*.building_preview_valid) "true" else "false"}) catch "-- Map Building Preview Valid: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Map Selection Dragging: {s}", .{if (map_ptr.*.selection.dragging) "true" else "false"}) catch "-- Map Building Preview Valid: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    const map_selection_start = map_ptr.*.selection.start;
    if (map_selection_start) |start| {
        label = std.fmt.allocPrint(allocator, "-- Map Selection Start: ({d}, {d})", .{ start.x, start.y }) catch "-- Map Selection Start: Unknown";
    } else label = std.fmt.allocPrint(allocator, "-- Map Selection Start: null", .{}) catch "-- Map Selection Start: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Map Selection End: ({d}, {d})", .{ map_ptr.*.selection.end.x, map_ptr.*.selection.end.y }) catch "-- Map Selection End: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    const map_selection_start_tile = map_ptr.*.selection.start_tile;
    if (map_selection_start_tile) |start_tile| {
        label = std.fmt.allocPrint(allocator, "-- Map Selection Start Tile: ({d}, {d})", .{ start_tile.x, start_tile.y }) catch "-- Map Selection Start Tile: Unknown";
    } else label = std.fmt.allocPrint(allocator, "-- Map Selection Start Tile: null", .{}) catch "-- Map Selection Start Tile: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Map Selection Start Screen: ({d}, {d})", .{ map_ptr.*.selection.start_screen.x, map_ptr.*.selection.start_screen.y }) catch "-- Map Selection Start Screen: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Map Selection Preview Count: {d}", .{map_ptr.*.selection.preview.items.len}) catch "-- Map Selection Preview Count: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    for (map_ptr.*.selection.preview.items, 0..) |preview_tile, index| {
        label = std.fmt.allocPrint(allocator, "---- Preview Tile {d}: ({d}, {d})", .{ index, preview_tile.x, preview_tile.y }) catch "-- Preview Tile: Unknown";
        Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
        allocator.free(label);
        pos_ptr.*.y += font_size_f32;
    }

    label = std.fmt.allocPrint(allocator, "-- Map Selection Selected Tiles Count: {d}", .{map_ptr.*.selection.selected_tiles.items.len}) catch "-- Map Selection Selected Tiles Count: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    for (map_ptr.*.selection.selected_tiles.items, 0..) |selected_tile, index| {
        label = std.fmt.allocPrint(allocator, "---- Selected Tile {d}: ({d}, {d})", .{ index, selected_tile.x, selected_tile.y }) catch "-- Selected Tile: Unknown";
        Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
        allocator.free(label);
        pos_ptr.*.y += font_size_f32;
    }
}

const DrawMapBuildingDetailsOpts = struct { font: ?rl.Font = null, font_size: u8 = 16, color: rl.Color = rl.Color.black };
pub fn drawMapBuildingDetails(map_ptr: *Map, pos_ptr: *rl.Vector2, allocator: std.mem.Allocator, opts: DrawMapBuildingDetailsOpts) void {
    const font = opts.font;
    const color = opts.color;
    const font_size = opts.font_size;
    const font_size_f32 = @as(f32, @floatFromInt(opts.font_size));
    Draw.text(allocator, font, "Map Building Details", pos_ptr, .{ .font_size = font_size * 2, .color = color });
    pos_ptr.*.y += font_size_f32 * 2;

    var label = std.fmt.allocPrint(allocator, "-- Map Building Count: {d}", .{map_ptr.*.buildings.items.len}) catch "-- Map Building Count: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    for (map_ptr.*.buildings.items, 0..) |building, index| {
        label = std.fmt.allocPrint(allocator, "-- Building {d}", .{index}) catch "-- Building: Unknown";
        Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
        allocator.free(label);
        pos_ptr.*.y += font_size_f32;

        const dimensions = building.dimensions();
        label = std.fmt.allocPrint(allocator, "---- Building Dimensions: ({d}, {d})", .{ dimensions[0], dimensions[1] }) catch "-- Building Dimensions: Unknown";
        Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
        allocator.free(label);
        pos_ptr.*.y += font_size_f32;

        const tile = building.tile();
        label = std.fmt.allocPrint(allocator, "---- Building Tile: ({d}, {d})", .{ tile.x, tile.y }) catch "-- Building Tile: Unknown";
        Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
        allocator.free(label);
        pos_ptr.*.y += font_size_f32;

        const building_fits = building.fits(map_ptr.*.tile_count_x, map_ptr.*.tile_count_y);
        label = std.fmt.allocPrint(allocator, "---- Building Fits: {s}", .{if (building_fits) "true" else "false"}) catch "-- Building Fits: Unknown";
        Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
        allocator.free(label);
        pos_ptr.*.y += font_size_f32;

        var building_overlaps = false;
        for (map_ptr.*.buildings.items, 0..) |other, other_index| {
            if (other_index != index and building.overlaps(other)) {
                building_overlaps = true;
                break;
            }
        }
        label = std.fmt.allocPrint(allocator, "---- Building Overlaps: {s}", .{if (building_overlaps) "true" else "false"}) catch "-- Building Fits: Unknown";
        Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
        allocator.free(label);
        pos_ptr.*.y += font_size_f32;
    }
}

const DrawMiniMapDetailsOpts = struct { font: ?rl.Font = null, font_size: u8 = 16, color: rl.Color = rl.Color.black };
pub fn drawMiniMapDetails(mini_map_ptr: *MiniMap, pos_ptr: *rl.Vector2, allocator: std.mem.Allocator, opts: DrawMiniMapDetailsOpts) void {
    const font = opts.font;
    const color = opts.color;
    const font_size = opts.font_size;
    const font_size_f32 = @as(f32, @floatFromInt(opts.font_size));
    Draw.text(allocator, font, "Mini Map Details", pos_ptr, .{ .font_size = font_size * 2, .color = color });
    pos_ptr.*.y += font_size_f32 * 2;

    var label = std.fmt.allocPrint(allocator, "-- Mini Map Padding: {d}", .{mini_map_ptr.*.pad}) catch "-- Mini Map Padding: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Mini Map Dragging: {s}", .{if (mini_map_ptr.*.dragging) "true" else "false"}) catch "-- Mini Map Dragging: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Mini Map Mouse Over: {s}", .{if (mini_map_ptr.*.mouse_over) "true" else "false"}) catch "-- Mini Map Mouse Over: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Mini Map Placement: {s}", .{mini_map_ptr.*.placement.toSlice(.{})}) catch "-- Mini Map Placement: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Mini Map Size: ({d}, {d})", .{ mini_map_ptr.*.size.x, mini_map_ptr.*.size.y }) catch "-- Mini Map Size: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Mini Map Map Rec: ({d}, {d}, {d}, {d})", .{ mini_map_ptr.*.map_rec.x, mini_map_ptr.*.map_rec.y, mini_map_ptr.*.map_rec.width, mini_map_ptr.*.map_rec.height }) catch "-- Mini Map Map Rec: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Mini Map Background Rec: ({d}, {d}, {d}, {d})", .{ mini_map_ptr.*.background_rec.x, mini_map_ptr.*.background_rec.y, mini_map_ptr.*.background_rec.width, mini_map_ptr.*.background_rec.height }) catch "-- Mini Map Background Rec: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Mini Map Raylib Camera Target: ({d}, {d})", .{ mini_map_ptr.*.rl_camera.target.x, mini_map_ptr.*.rl_camera.target.y }) catch "-- Mini Map Raylib Camera Target: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Mini Map Raylib Camera Offset: ({d}, {d})", .{ mini_map_ptr.*.rl_camera.offset.x, mini_map_ptr.*.rl_camera.offset.y }) catch "-- Mini Map Raylib Camera Offset: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Mini Map Raylib Camera Zoom: {d}", .{mini_map_ptr.*.rl_camera.zoom}) catch "-- Mini Map Raylib Camera Zoom: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;

    label = std.fmt.allocPrint(allocator, "-- Mini Map Raylib Camera Rotation: {d}", .{mini_map_ptr.*.rl_camera.rotation}) catch "-- Mini Map Raylib Camera Rotation: Unknown";
    Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
    allocator.free(label);
    pos_ptr.*.y += font_size_f32;
}
