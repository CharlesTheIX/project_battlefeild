const std = @import("std");
const rl = @import("raylib");
const Draw = @import("../lib/draw.zig").Draw;
const MainHub = @import("../lib/main_hub_comps/main_hub.zig").MainHub;
const sliceToSentinel = @import("../lib/utils.zig").sliceToSentinel;

pub fn drawMainHubScreen(allocator: std.mem.Allocator, pos_ptr: *rl.Vector2, main_hub_ptr: *MainHub, font: ?rl.Font) void {
    Draw.text(allocator, font, "Main Hub", pos_ptr, .{});
    pos_ptr.*.y += 48;
    const font_size: u8 = 24;
    var label: []const u8 = "-- Main Hub Mouse Over";
    const mouse_over = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (main_hub_ptr.*.mouse_over) "true" else "false" }) catch "unknown";
    const mouse_over_sentinel = sliceToSentinel(allocator, mouse_over);
    Draw.text(allocator, font, mouse_over_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(mouse_over);
    allocator.free(mouse_over_sentinel);

    label = "-- Main Hub Placement";
    var placement = main_hub_ptr.*.placement;
    const placement_slice = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, placement.toSlice(.{}) }) catch "unknown";
    const placement_sentinel = sliceToSentinel(allocator, placement_slice);
    Draw.text(allocator, font, placement_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(placement_slice);
    allocator.free(placement_sentinel);

    label = "-- Main Hub Sidebar Rectangle";
    const sidebar_rec = main_hub_ptr.*.sidebar_rec;
    const sidebar_rec_slice = std.fmt.allocPrint(allocator, "{s}: ({d}, {d}, {d}, {d})", .{ label, sidebar_rec.x, sidebar_rec.y, sidebar_rec.width, sidebar_rec.height }) catch "unknown";
    const sidebar_rec_sentinel = sliceToSentinel(allocator, sidebar_rec_slice);
    Draw.text(allocator, font, sidebar_rec_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(sidebar_rec_slice);
    allocator.free(sidebar_rec_sentinel);

    label = "-- Main Hub Expanded";
    const expanded = std.fmt.allocPrint(allocator, "{s}: {s}", .{ label, if (main_hub_ptr.*.expanded) "true" else "false" }) catch "unknown";
    const expanded_sentinel = sliceToSentinel(allocator, expanded);
    Draw.text(allocator, font, expanded_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(expanded);
    allocator.free(expanded_sentinel);

    label = "-- Main Hub Padding";
    const pad = std.fmt.allocPrint(allocator, "{s}: {d}", .{ label, main_hub_ptr.*.pad }) catch "unknown";
    const pad_sentinel = sliceToSentinel(allocator, pad);
    Draw.text(allocator, font, pad_sentinel, pos_ptr, .{ .font_size = font_size });
    pos_ptr.*.y += 32;
    allocator.free(pad);
    allocator.free(pad_sentinel);
}
