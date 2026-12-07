const std = @import("std");

pub const ImageData = struct {
    width: u32,
    height: u32,

    pub fn extractFromDataSlice(slice: []const u8) ?ImageData {
        var width: ?u32 = null;
        var height: ?u32 = null;
        var image_data: ImageData = .{ .width = 0, .height = 0 };
        var slice_it = std.mem.splitSequence(u8, slice, "\n");
        while (slice_it.next()) |line| {
            if (line.len == 0) continue;
            if (line[0] == '#') continue;
            var key_value = std.mem.splitSequence(u8, line, "=");
            const key = key_value.next() orelse continue;
            const value = key_value.next() orelse continue;
            if (std.mem.eql(u8, key, "width")) width = std.fmt.parseInt(u32, value, 10) catch continue;
            if (std.mem.eql(u8, key, "height")) height = std.fmt.parseInt(u32, value, 10) catch continue;
        }
        if (width) |w| {
            image_data.width = w;
        } else return null;
        if (height) |h| {
            image_data.height = h;
        } else return null;
        return image_data;
    }
};
