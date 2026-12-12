const std = @import("std");
const rl = @import("raylib");
const AssetData = @import("asset_comps/asset_data.zig").AssetData;
const sliceToSentinel = @import("utils.zig").sliceToSentinel;

pub const Draw = struct {
    pub fn assetImageTexture(
        tex: ?rl.Texture2D,
        asset_name: AssetData,
        dest_rec: rl.Rectangle,
        opts: struct { src_rec: ?rl.Rectangle = null, origin: rl.Vector2 = .zero(), rotation: f32 = 0.0, tint: rl.Color = .white },
    ) void {
        if (tex) |_tex| {
            const asset_data = asset_name.toImageData();
            if (asset_data) |data| {
                const tint = opts.tint;
                const origin = opts.origin;
                const rotation = opts.rotation;
                const src_rec = rl.Rectangle.init(0, 0, @as(f32, @floatFromInt(data.width)), @as(f32, @floatFromInt(data.height)));
                rl.drawTexturePro(_tex, src_rec, dest_rec, origin, rotation, tint);
            } else std.debug.print("Failed to get asset data\n", .{});
        }
    }

    pub fn circle(
        centre: rl.Vector2,
        radius: f32,
        color: rl.Color,
        opts: struct { thickness: f32 = 0 },
    ) void {
        if (opts.thickness <= 0) {
            rl.drawCircleV(centre, radius, color);
        } else rl.drawCircleLinesV(centre, radius, color);
    }

    pub fn grid(area: rl.Rectangle, tile_size: f32, color: rl.Color) void {
        var x = area.x;
        while (x <= area.x + area.width) : (x += tile_size) {
            rl.drawLineV(rl.Vector2.init(x, area.y), rl.Vector2.init(x, area.y + area.height), color);
        }
        var y = area.y;
        while (y <= area.y + area.height) : (y += tile_size) {
            rl.drawLineV(rl.Vector2.init(area.x, y), rl.Vector2.init(area.x + area.width, y), color);
        }
    }

    pub fn line(
        p1_ptr: *rl.Vector2,
        p2_ptr: *rl.Vector2,
        color: rl.Color,
        opts: struct { thickness: f32 = 0 },
    ) void {
        if (opts.thickness <= 0) {
            rl.drawLineV(p1_ptr.*, p2_ptr.*, color);
        } else rl.drawLineEx(p1_ptr.*, p2_ptr.*, opts.thickness, color);
    }

    pub fn rectangle(
        rec: rl.Rectangle,
        opts: struct { color: rl.Color = .white, origin: rl.Vector2 = .zero(), rotation: f32 = 0.0, has_border: bool = false, border_thickness: f32 = 1.0, border_color: rl.Color = .white },
    ) void {
        rl.drawRectanglePro(rec, opts.origin, opts.rotation, opts.color);
        if (opts.has_border) rl.drawRectangleLinesEx(rec, opts.border_thickness, opts.border_color);
    }

    pub fn text(
        allocator: std.mem.Allocator,
        font: ?rl.Font,
        content: []const u8,
        pos_ptr: *rl.Vector2,
        opts: struct { font_size: u8 = 32, color: rl.Color = .white, origin: rl.Vector2 = .zero(), rotation: f32 = 0.0, spacing: f32 = 1.0 },
    ) void {
        const tint = opts.color;
        const content_sentinel = sliceToSentinel(allocator, content);
        defer allocator.free(content_sentinel);
        if (font) |f| {
            const origin = opts.origin;
            const spacing = opts.spacing;
            const rotation = opts.rotation;
            const font_size = @as(f32, @floatFromInt(opts.font_size));
            rl.drawTextPro(f, content_sentinel, pos_ptr.*, origin, rotation, font_size, spacing, tint);
        } else {
            const pos_x = @as(i32, @intFromFloat(pos_ptr.*.x));
            const pos_y = @as(i32, @intFromFloat(pos_ptr.*.y));
            const font_size = @as(i32, @intCast(opts.font_size));
            rl.drawText(content_sentinel, pos_x, pos_y, font_size, tint);
        }
    }
    pub fn texture(
        tex: ?rl.Texture2D,
        dest_rec: rl.Rectangle,
        src_rec: rl.Rectangle,
        opts: struct { origin: rl.Vector2 = .zero(), rotation: f32 = 0.0, tint: rl.Color = .white },
    ) void {
        if (tex) |_tex| {
            const tint = opts.tint;
            const origin = opts.origin;
            const rotation = opts.rotation;
            rl.drawTexturePro(_tex, src_rec, dest_rec, origin, rotation, tint);
        }
    }

    pub fn triangle(
        p1_ptr: *rl.Vector2,
        p2_ptr: *rl.Vector2,
        p3_ptr: *rl.Vector2,
        color: rl.Color,
    ) void {
        rl.drawTriangle(p1_ptr.*, p2_ptr.*, p3_ptr.*, color);
    }
};
