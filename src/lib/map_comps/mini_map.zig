const std = @import("std");
const rl = @import("raylib");
const Draw = @import("../draw.zig").Draw;
const Map = @import("map.zig").Map;
const Camera = @import("../camera.zig").Camera;
const InputHandler = @import("../input_comps/input_handler.zig").InputHandler;
const getScreenDimensions = @import("../utils.zig").getScreenDimensions;

pub const MiniMap = struct {
    pad: u8 = 8,
    mouse_over: bool = false,
    placement: MiniMapPlacement = .Right,
    size: rl.Vector2 = .init(240, 180),
    background_rec: rl.Rectangle = .init(0, 0, 0, 0),
    map_rec: rl.Rectangle = .init(0, 0, 0, 0),
    rl_camera: rl.Camera2D = .{ .offset = .zero(), .target = .zero(), .rotation = 0, .zoom = 1 },

    pub fn draw(self: *const MiniMap, map: *const Map, camera: *const Camera) void {
        if (self.map_rec.width <= 0 or self.map_rec.height <= 0) return;
        Draw.rectangle(self.background_rec, .{ .color = rl.Color.black.alpha(0.85), .has_border = true, .border_color = rl.Color.orange });
        rl.beginScissorMode(@intFromFloat(self.map_rec.x), @intFromFloat(self.map_rec.y), @intFromFloat(self.map_rec.width), @intFromFloat(self.map_rec.height));
        rl.beginMode2D(self.rl_camera);
        map.draw();
        rl.endMode2D();
        const corners = self.getViewportCorners(getScreenDimensions(), camera.rl_camera);
        const fill = rl.Color.orange.alpha(0.15);
        rl.drawTriangle(corners[0], corners[3], corners[2], fill);
        rl.drawTriangle(corners[0], corners[2], corners[1], fill);
        for (corners, 0..) |corner, i| {
            rl.drawLineEx(corner, corners[(i + 1) % corners.len], 2, rl.Color.orange);
        }
        rl.endScissorMode();
    }

    pub fn deinit(self: *MiniMap) void {
        _ = self;
    }

    pub fn init() MiniMap {
        return MiniMap{};
    }

    pub fn getViewportCorners(self: *const MiniMap, screen: rl.Vector2, camera: rl.Camera2D) [4]rl.Vector2 {
        const screen_corners = [4]rl.Vector2{ .zero(), .init(screen.x, 0), screen, .init(0, screen.y) };
        var corners: [4]rl.Vector2 = undefined;
        for (screen_corners, 0..) |corner, i| {
            corners[i] = rl.getWorldToScreen2D(rl.getScreenToWorld2D(corner, camera), self.rl_camera);
        }
        return corners;
    }

    pub fn resize(self: *MiniMap, screen: rl.Vector2, map: *const Map) void {
        self.mouse_over = false;
        self.map_rec = .init(0, 0, 0, 0);
        self.background_rec = .init(0, 0, 0, 0);
        if (map.tile_count_x == 0 or map.tile_count_y == 0) return;
        const pad: f32 = @floatFromInt(self.pad);
        const width = @min(self.size.x, screen.x - pad * 2);
        const height = @min(self.size.y, screen.y - pad * 2);
        if (width <= pad * 2 or height <= pad * 2) return;
        const x = if (self.placement == .Right) screen.x - width - pad else pad;
        self.background_rec = .init(x, screen.y - height - pad, width, height);
        const bounds = map.getMapRec(.{});
        const scale = @min((width - pad * 2) / bounds.width, (height - pad * 2) / bounds.height);
        const centre = rl.Vector2.init(x + width * 0.5, self.background_rec.y + height * 0.5);
        self.map_rec = .init(centre.x - bounds.width * scale * 0.5, centre.y - bounds.height * scale * 0.5, bounds.width * scale, bounds.height * scale);
        self.rl_camera = .{
            .offset = centre,
            .target = .init(bounds.x + bounds.width * 0.5, bounds.y + bounds.height * 0.5),
            .rotation = 0,
            .zoom = scale,
        };
    }

    pub fn update(self: *MiniMap, map: *const Map, camera: *Camera, input_handler: *InputHandler) void {
        self.resize(getScreenDimensions(), map);
        if (self.map_rec.width <= 0 or self.map_rec.height <= 0) return;
        if (!rl.isWindowFocused() or !rl.isCursorOnScreen()) return;
        const pos = input_handler.mouse.pos;
        self.mouse_over = rl.checkCollisionPointRec(pos, self.background_rec);
        if (!self.mouse_over or !rl.checkCollisionPointRec(pos, self.map_rec)) return;
        input_handler.mouse.setCursor(.PointingHand);
        if (rl.isMouseButtonPressed(.left)) {
            camera.movement.mouse_pan_active = false;
            camera.setMovementTarget(rl.getScreenToWorld2D(pos, self.rl_camera));
            std.log.info("Minimap click: screen=({d}, {d}), world=({d}, {d}), camera offset=({d}, {d})", .{ pos.x, pos.y, camera.rl_camera.target.x, camera.rl_camera.target.y, camera.rl_camera.offset.x, camera.rl_camera.offset.y });
        }
    }
};

pub const MiniMapPlacement = enum {
    Left,
    Right,
    pub fn toSlice(self: MiniMapPlacement, opts: struct { case: enum { Upper, Lower } = .Upper }) []const u8 {
        const c = opts.case;
        return switch (self) {
            .Left => if (c == .Upper) "Left" else "left",
            .Right => if (c == .Upper) "Right" else "right",
        };
    }
};
