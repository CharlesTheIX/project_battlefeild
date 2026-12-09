const std = @import("std");
const rl = @import("raylib");
const Draw = @import("draw.zig").Draw;
const Map = @import("map_comps/map.zig").Map;
const AssetData = @import("asset_comps/asset_data.zig").AssetData;
const AssetImage = @import("asset_comps/asset_image.zig").AssetImage;
const SpriteData = @import("asset_comps/sprite_data.zig").SpriteData;

const SpriteDirection = enum {
    Up,
    Left,
    Down,
    Right,
    UpLeft,
    UpRight,
    DownLeft,
    DownRight,
    pub fn toSlice(self: SpriteDirection) []const u8 {
        return switch (self) {
            .Up => "Up",
            .Down => "Down",
            .Left => "Left",
            .Right => "Right",
            .UpLeft => "UpLeft",
            .UpRight => "UpRight",
            .DownLeft => "DownLeft",
            .DownRight => "DownRight",
        };
    }
};

pub const Sprite = struct {
    tile: rl.Vector2 = .zero(),
    texture: ?rl.Texture = null,
    sprite_data: ?SpriteData = null,

    pub fn deinit(self: *Sprite) void {
        if (self.texture) |tex| rl.unloadTexture(tex);
    }

    pub fn draw(self: *Sprite, map: *const Map) void {
        if (map.tile_count_x == 0 or map.tile_count_y == 0) return;
        if (self.texture) |tex| {
            if (self.sprite_data) |sd| {
                const core_rec = sd.rest.rec_data.core;
                if (core_rec) |cr| {
                    var src_rec = cr;
                    const center = map.tileToWorld(.init(self.tile.x, self.tile.y));
                    src_rec.y += if (sd.rest.direction_offsets.down_left) |do| do.y else 0;
                    Draw.texture(tex, .init(center.x - 17, center.y - 30, 34, 30), src_rec, .{});
                }
            }
        }
    }

    pub fn init(map: *const Map) Sprite {
        const max_x: f32 = @floatFromInt(map.tile_count_x -| 1);
        const max_y: f32 = @floatFromInt(map.tile_count_y -| 1);
        var tile = rl.Vector2.init(
            std.math.clamp(@floor(map.init_tile_focus.x), 0, max_x),
            std.math.clamp(@floor(map.init_tile_focus.y), 0, max_y),
        );
        if (tile.x < max_x) {
            tile.x += 1;
        } else if (tile.x > 0) {
            tile.x -= 1;
        }
        if (tile.y < max_y) {
            tile.y += 1;
        } else if (tile.y > 0) {
            tile.y -= 1;
        }
        return Sprite{ .tile = tile };
    }

    pub fn load(self: *Sprite) void {
        const asset_data: AssetData = .Sprite1;
        const asset_image: AssetImage = .Sprite1;
        const texture = asset_image.toTexture();
        const sprite_data = asset_data.toSpriteData();
        if (sprite_data) |sd| {
            if (texture) |tex| {
                self.texture = tex;
                self.sprite_data = sd;
            } else @panic("Unable to get sprite texture");
        } else @panic("Unable to get sprite data");
    }
};
