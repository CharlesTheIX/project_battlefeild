const std = @import("std");
const rl = @import("raylib");

const tile_size = 32;

pub fn getCustomFont(allocator: std.mem.Allocator, opts: struct { size: u8 = 255 }) rl.Font {
    const size = opts.size;
    const font_size_i32 = @as(i32, @intCast(size));
    const content_asset = @import("embedded_assets");
    const font_data = allocator.dupe(u8, content_asset.jetbrains_ttf) catch @panic("Failed to duplicate font data");
    defer allocator.free(font_data);
    const default_font = rl.getFontDefault() catch @panic("Failed to access raylib's default font");
    const font = rl.loadFontFromMemory(".ttf", font_data, font_size_i32, null) catch default_font;
    return font;
}

pub fn getScreenDimensions() rl.Vector2 {
    return rl.Vector2{ .x = @as(f32, @floatFromInt(rl.getScreenWidth())), .y = @as(f32, @floatFromInt(rl.getScreenHeight())) };
}

pub fn getTextWidth(allocator: std.mem.Allocator, font: ?rl.Font, text: []const u8, font_size: u8) f32 {
    const text_sentinel = sliceToSentinel(allocator, text);
    defer allocator.free(text_sentinel);
    if (font) |f| return rl.measureTextEx(f, text_sentinel, @floatFromInt(font_size), 1.0).x;
    return @floatFromInt(rl.measureText(text_sentinel, font_size));
}

pub fn getTileDimensions(map_type: MapType) rl.Vector2 {
    var tile_height = @as(f32, @floatFromInt(tile_size));
    const tile_width: f32 = @as(f32, @floatFromInt(tile_size));
    switch (map_type) {
        .Orthographic => {},
        else => tile_height = tile_width * 0.5,
    }
    return rl.Vector2.init(tile_width, tile_height);
}

pub fn invertScroll(scroll_ptr: *rl.Vector2) rl.Vector2 {
    return rl.Vector2{ .x = scroll_ptr.*.x * -1, .y = scroll_ptr.*.y * -1 };
}

pub const MapType = enum {
    Invalid,
    Isometric,
    Orthographic,
    pub fn fromSlice(slice: []const u8) MapType {
        if (std.mem.eql(u8, slice, "isometric")) return .Isometric;
        if (std.mem.eql(u8, slice, "orthographic")) return .Orthographic;
        return .Invalid;
    }
    pub fn toSlice(self: MapType, opts: struct { case: enum { Upper, Lower } = .Upper }) []const u8 {
        const c = opts.case;
        return switch (self) {
            .Isometric => if (c == .Upper) "Isometric" else "isometric",
            .Orthographic => if (c == .Upper) "Orthographic" else "orthographic",
            .Invalid => if (c == .Upper) "Invalid" else "invalid",
        };
    }
};

pub fn rotateVector(v: rl.Vector2, angle_degrees: f32) rl.Vector2 {
    const angle_radians = angle_degrees * std.math.pi / 180.0;
    const cos_a = @cos(angle_radians);
    const sin_a = @sin(angle_radians);
    return .{ .x = v.x * cos_a - v.y * sin_a, .y = v.x * sin_a + v.y * cos_a };
}

pub fn sliceToSentinel(allocator: std.mem.Allocator, slice: []const u8) [:0]const u8 {
    return allocator.dupeSentinel(u8, slice, 0) catch @panic("Filed to create sentinel slice");
}

pub fn writeLine(writer_ptr: *std.Io.Writer, content: []const u8, opts: struct { new_line: bool = true }) void {
    writer_ptr.writeAll(content) catch std.debug.print("Failed to write content\n", .{});
    if (opts.new_line) writer_ptr.writeAll("\n") catch std.debug.print("Failed to write new line\n", .{});
    writer_ptr.flush() catch std.debug.print("Failed to flush writer\n", .{});
}
