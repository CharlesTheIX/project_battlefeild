const std = @import("std");
const rl = @import("raylib");
const Map = @import("../map_comps/map.zig").Map;
const MouseClick = @import("../input_comps/mouse_click.zig").MouseClick;
const KeyboardKey = @import("../input_comps/keyboard_key.zig").KeyboardKey;
const invertScroll = @import("../utils.zig").invertScroll;
const InputHandler = @import("../input_comps/input_handler.zig").InputHandler;
const rotateVector = @import("../utils.zig").rotateVector;
const getScreenDimensions = @import("../utils.zig").getScreenDimensions;

pub const CameraZoom = @import("lib/camera_zoom.zig").CameraZoom;
pub const CameraState = @import("lib/camera_state.zig").CameraState;
pub const CameraMovement = @import("lib/camera_movement.zig").CameraMovement;
pub const CameraRotation = @import("lib/camera_rotation.zig").CameraRotation;

pub const Camera = struct {
    zoom: CameraZoom,
    rl_camera: rl.Camera2D,
    rotation: CameraRotation,
    movement: CameraMovement,
    snap_to_map: bool = true,
    state: CameraState = .Free,
    recenter_active: bool = false,

    pub fn deinit(self: *Camera) void {
        _ = self;
    }

    pub fn init(offset: rl.Vector2) Camera {
        const zoom = CameraZoom{};
        const rotation = CameraRotation{};
        const movement = CameraMovement.init(.zero());
        const rl_camera = rl.Camera2D{ .zoom = zoom.target, .offset = offset, .rotation = rotation.target, .target = movement.target };
        return Camera{ .zoom = zoom, .rotation = rotation, .movement = movement, .rl_camera = rl_camera };
    }

    pub fn load(self: *Camera, map_ptr: *Map) void {
        const camera_offset = getScreenDimensions().scale(0.5);
        const camera_movement_target = map_ptr.*.tileToWorld(map_ptr.*.init_tile_focus.add(.init(0.5, 0.5)));
        self.resize(camera_offset);
        self.setMovementTarget(camera_movement_target);
    }

    pub fn resize(self: *Camera, offset: rl.Vector2) void {
        self.rl_camera.offset = offset;
    }

    pub fn setMovementTarget(self: *Camera, target: rl.Vector2) void {
        self.movement.target = target;
        self.rl_camera.target = target;
        self.movement.mouse_pan_start = target;
        self.movement.mouse_pan_target = target;
        self.recenter_active = false;
    }

    pub fn recenter(self: *Camera, target: rl.Vector2) void {
        self.movement.mouse_pan_active = false;
        self.movement.target = target;
        self.recenter_active = true;
    }

    pub fn setRotationTarget(self: *Camera, target: f32) void {
        self.rotation.target = target;
    }

    pub fn setZoomTarget(self: *Camera, target: f32) void {
        self.zoom.target = std.math.clamp(target, self.zoom.min, self.zoom.max);
    }

    pub fn snapToMap(self: *Camera, map: *const Map, viewport: rl.Rectangle) void {
        if (!self.snap_to_map) return;
        const zoom = @max(self.rl_camera.zoom, 0.0001);
        const viewport_center = rl.Vector2.init(viewport.x + viewport.width * 0.5, viewport.y + viewport.height * 0.5);
        const world_offset = rotateVector(viewport_center.subtract(self.rl_camera.offset).scale(1.0 / zoom), -self.rl_camera.rotation);
        if (map.map_type == .Orthographic) {
            const map_rec = map.getMapRec(.{});
            const horizontal = rotateVector(.init(viewport.width * 0.5 / zoom, 0), -self.rl_camera.rotation);
            const vertical = rotateVector(.init(0, viewport.height * 0.5 / zoom), -self.rl_camera.rotation);
            const half_width = @min(@abs(horizontal.x) + @abs(vertical.x), map_rec.width * 0.5);
            const half_height = @min(@abs(horizontal.y) + @abs(vertical.y), map_rec.height * 0.5);
            for ([_]*rl.Vector2{ &self.rl_camera.target, &self.movement.target }) |target| {
                var center = target.*.add(world_offset);
                center.x = std.math.clamp(center.x, map_rec.x + half_width, map_rec.x + map_rec.width - half_width);
                center.y = std.math.clamp(center.y, map_rec.y + half_height, map_rec.y + map_rec.height - half_height);
                target.* = center.subtract(world_offset);
            }
            return;
        }
        const margin: f32 = 5;
        const max_x = @as(f32, @floatFromInt(map.tile_count_x)) + margin;
        const max_y = @as(f32, @floatFromInt(map.tile_count_y)) + margin;
        for ([_]*rl.Vector2{ &self.rl_camera.target, &self.movement.target }) |target| {
            var tile = map.worldToTile(target.*.add(world_offset));
            tile.x = std.math.clamp(tile.x, -margin, max_x);
            tile.y = std.math.clamp(tile.y, -margin, max_y);
            target.* = map.tileToWorld(tile).subtract(world_offset);
        }
    }

    pub fn update(self: *Camera, input_handler_ptr: *InputHandler, opts: struct { target: ?rl.Vector2 = null, map: ?*const Map = null, viewport: ?rl.Rectangle = null, mouse_blocked: bool = false, keyboard_blocked: bool = false }) void {
        const screen = getScreenDimensions();
        const viewport = opts.viewport orelse rl.Rectangle.init(0, 0, screen.x, screen.y);
        switch (self.state) {
            .Fixed => {
                if (self.recenter_active) self.lerpMovement();
                return;
            },
            .Free => {
                self.updateZoom(input_handler_ptr, opts.mouse_blocked);
                self.updateMovement(input_handler_ptr, opts.mouse_blocked, opts.keyboard_blocked);
                self.lerpMovement();
                if (self.snap_to_map) {
                    if (opts.map) |map| self.snapToMap(map, viewport);
                } else self.updateRotation(input_handler_ptr, opts.mouse_blocked);
                return;
            },
            .Follow => {
                self.updateZoom(input_handler_ptr, opts.mouse_blocked);
                if (!self.recenter_active) {
                    if (opts.target) |t| {
                        self.movement.target = t;
                    } else self.movement.target = self.rl_camera.target;
                }
                self.lerpMovement();
                if (opts.map) |map| self.snapToMap(map, viewport);
                return;
            },
        }
    }

    fn updateMovement(self: *Camera, input_handler_ptr: *InputHandler, mouse_blocked: bool, keyboard_blocked: bool) void {
        if (self.movement.update_from_click) {
            self.updateMovementFromClick(input_handler_ptr, mouse_blocked);
        } else self.movement.mouse_pan_active = false;
        if (self.movement.update_from_mouse and !mouse_blocked) self.updateMovementFromScroll(input_handler_ptr);
        if (!keyboard_blocked and !self.movement.mouse_pan_active and self.movement.update_from_keyboard) self.updateMovementFromInput(input_handler_ptr);
    }

    fn lerpMovement(self: *Camera) void {
        const diff = self.movement.target.subtract(self.rl_camera.target);
        if (self.recenter_active and @abs(diff.x) < 0.001 and @abs(diff.y) < 0.001) {
            self.rl_camera.target = self.movement.target;
            self.recenter_active = false;
            return;
        }
        const next = self.rl_camera.target.add(diff.scale(self.movement.lerp_speed));
        if (self.recenter_active and next.x == self.rl_camera.target.x and next.y == self.rl_camera.target.y and self.movement.lerp_speed > 0) {
            self.rl_camera.target = self.movement.target;
            self.recenter_active = false;
        } else self.rl_camera.target = next;
    }

    fn updateMovementFromClick(self: *Camera, input_handler_ptr: *InputHandler, mouse_blocked: bool) void {
        var mouse = input_handler_ptr.*.mouse;
        const middle_click_active = !mouse_blocked and mouse.activeClicksInclude(&[_]MouseClick{.Middle}, .{});
        if (middle_click_active) {
            input_handler_ptr.*.mouse.setCursor(.ResizeALL);
            const mouse_pos = mouse.pos;
            if (!self.movement.mouse_pan_active) {
                self.movement.mouse_pan_active = true;
                self.movement.mouse_pan_start = mouse_pos;
                self.movement.mouse_pan_target = self.rl_camera.target;
            } else {
                var delta = mouse_pos.subtract(self.movement.mouse_pan_start);
                delta = rotateVector(delta, -self.rl_camera.rotation);
                self.movement.target = self.movement.mouse_pan_target.subtract(delta.scale(1.0 / self.rl_camera.zoom));
            }
        } else self.movement.mouse_pan_active = false;
    }

    fn updateMovementFromInput(self: *Camera, input_handler_ptr: *InputHandler) void {
        var movement = rl.Vector2.zero();
        var kb = input_handler_ptr.*.keyboard;
        var speed = self.movement.speed;
        if (kb.activeKeysInclude(&[_]KeyboardKey{ .LeftShift, .RightShift }, .{})) speed *= 4;
        if (kb.activeKeysInclude(&[_]KeyboardKey{ .W, .Up }, .{})) movement.y -= 1;
        if (kb.activeKeysInclude(&[_]KeyboardKey{ .A, .Left }, .{})) movement.x -= 1;
        if (kb.activeKeysInclude(&[_]KeyboardKey{ .S, .Down }, .{})) movement.y += 1;
        if (kb.activeKeysInclude(&[_]KeyboardKey{ .D, .Right }, .{})) movement.x += 1;
        if (movement.x == 0 and movement.y == 0) return;
        movement = rotateVector(movement, -self.rl_camera.rotation);
        movement = movement.normalize();
        movement = movement.scale(speed * self.movement.lerp_speed / self.rl_camera.zoom);
        self.movement.target = self.movement.target.add(movement);
    }

    fn updateMovementFromScroll(self: *Camera, input_handler_ptr: *InputHandler) void {
        var kb = input_handler_ptr.*.keyboard;
        if (kb.activeKeysInclude(&[_]KeyboardKey{ .LeftShift, .RightShift }, .{})) return;
        var movement = invertScroll(&input_handler_ptr.*.mouse.scroll);
        movement = rotateVector(movement, -self.rl_camera.rotation);
        movement = movement.scale(self.movement.speed * self.movement.lerp_speed / self.rl_camera.zoom);
        self.movement.target = self.movement.target.add(movement);
    }

    fn updateRotation(self: *Camera, input_handler_ptr: *InputHandler, mouse_blocked: bool) void {
        if (self.rotation.update_from_mouse and !mouse_blocked) self.updateRotationFromScroll(input_handler_ptr);
        if (self.rotation.update_from_keyboard) self.updateRotationFromKeyboard(input_handler_ptr);
        const rotation_diff = self.rotation.target - self.rl_camera.rotation;
        if (@abs(rotation_diff) > 0.001) {
            self.rl_camera.rotation += rotation_diff * self.rotation.lerp_speed;
        } else self.rl_camera.rotation = self.rotation.target;
    }

    fn updateRotationFromKeyboard(self: *Camera, input_handler_ptr: *InputHandler) void {
        var kb = input_handler_ptr.*.keyboard;
        const rotate_left = kb.activeKeysInclude(&[_]KeyboardKey{.RightBracket}, .{});
        const rotate_right = kb.activeKeysInclude(&[_]KeyboardKey{.LeftBracket}, .{});
        if (rotate_left) self.rotation.target -= self.rotation.speed;
        if (rotate_right) self.rotation.target += self.rotation.speed;
    }

    fn updateRotationFromScroll(self: *Camera, input_handler_ptr: *InputHandler) void {
        if (input_handler_ptr.*.mouse.scroll.x == 0 and input_handler_ptr.*.mouse.scroll.y == 0) return;
        const has_rotation_modifier = input_handler_ptr.*.keyboard.activeKeysInclude(&[_]KeyboardKey{ .LeftAlt, .RightAlt }, .{});
        if (has_rotation_modifier) self.rotation.target += invertScroll(&input_handler_ptr.*.mouse.scroll).y * self.rotation.speed;
    }

    pub fn updateZoom(self: *Camera, input_handler_ptr: *InputHandler, mouse_blocked: bool) void {
        if (self.zoom.update_from_mouse and !mouse_blocked) self.updateZoomFromScroll(input_handler_ptr);
        if (self.zoom.update_from_keyboard) self.updateZoomFromInput(input_handler_ptr);
        const zoom_diff = self.zoom.target - self.rl_camera.zoom;
        if (@abs(zoom_diff) > 0.001) {
            self.rl_camera.zoom += zoom_diff * self.zoom.lerp_speed;
        } else self.rl_camera.zoom = self.zoom.target;
    }

    fn updateZoomFromInput(self: *Camera, input_handler_ptr: *InputHandler) void {
        var kb = input_handler_ptr.*.keyboard;
        const zoom_in = kb.activeKeysInclude(&[_]KeyboardKey{.Equal}, .{});
        const zoom_out = kb.activeKeysInclude(&[_]KeyboardKey{.Minus}, .{});
        if (zoom_in) self.setZoomTarget(self.zoom.target + self.zoom.speed);
        if (zoom_out) self.setZoomTarget(self.zoom.target - self.zoom.speed);
    }

    fn updateZoomFromScroll(self: *Camera, input_handler_ptr: *InputHandler) void {
        if (input_handler_ptr.*.mouse.scroll.y == 0 and input_handler_ptr.*.mouse.scroll.x == 0) return;
        if (input_handler_ptr.*.keyboard.activeKeysInclude(&[_]KeyboardKey{ .LeftShift, .RightShift }, .{})) {
            self.setZoomTarget(self.zoom.target + invertScroll(&input_handler_ptr.*.mouse.scroll).x * self.zoom.speed);
        }
    }
};
