const std = @import("std");
const rl = @import("raylib");
const MapType = @import("../../map_comps/map_type.zig").MapType;

pub const MapData = struct {
    tile_count_x: u32 = 0,
    tile_count_y: u32 = 0,
    map_type: MapType = .Isometric,
    init_tile_focus: rl.Vector2 = .zero(),

    pub fn extractFromDataSlice(slice: []const u8) ?MapData {
        var map_data: MapData = .{};
        var slice_it = std.mem.splitSequence(u8, slice, "\n");
        while (slice_it.next()) |line| {
            if (line.len == 0) continue;
            if (line[0] == '#') continue;
            var key_value = std.mem.splitSequence(u8, line, "=");
            const key = key_value.next() orelse continue;
            const value = key_value.next() orelse continue;
            if (std.mem.eql(u8, key, "tile_count_x")) map_data.tile_count_x = std.fmt.parseInt(u32, value, 10) catch continue;
            if (std.mem.eql(u8, key, "tile_count_y")) map_data.tile_count_y = std.fmt.parseInt(u32, value, 10) catch continue;
            if (std.mem.eql(u8, key, "map_type")) {
                const map_type = MapType.fromSlice(value);
                if (map_type != .Invalid) map_data.map_type = map_type;
            }
            if (std.mem.eql(u8, key, "init_tile_focus")) {
                var coords_it = std.mem.splitSequence(u8, value, ",");
                const x = coords_it.next() orelse continue;
                const y = coords_it.next() orelse continue;
                const fx = std.fmt.parseFloat(f32, x) catch continue;
                const fy = std.fmt.parseFloat(f32, y) catch continue;
                map_data.init_tile_focus = rl.Vector2{ .x = fx, .y = fy };
            }
        }
        return map_data;
    }
};
