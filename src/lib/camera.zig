const std = @import("std");
const rl = @import("raylib");
const Map = @import("map_comps/map.zig").Map;
const MouseClick = @import("input_comps/mouse.zig").MouseClick;
const KeyboardKey = @import("input_comps/keyboard.zig").KeyboardKey;
const invertScroll = @import("utils.zig").invertScroll;
const InputHandler = @import("input_comps/input_handler.zig").InputHandler;
const rotateVector = @import("utils.zig").rotateVector;
const getScreenDimensions = @import("utils.zig").getScreenDimensions;

pub const Camera = struct {
    zoom: CameraZoom,
    rl_camera: rl.Camera2D,
    rotation: CameraRotation,
    movement: CameraMovement,
    snap_to_map: bool = true,
    state: CameraState = .Free,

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
    }

    pub fn setRotationTarget(self: *Camera, target: f32) void {
        self.rotation.target = target;
    }

    pub fn setZoomTarget(self: *Camera, target: f32) void {
        self.zoom.target = std.math.clamp(target, self.zoom.min, self.zoom.max);
    }

    pub fn snapToMap(self: *Camera, map_rec_ptr: *rl.Rectangle, viewport: rl.Rectangle) void {
        if (!self.snap_to_map) return;
        var rl_camera = self.rl_camera;
        const zoom = @max(rl_camera.zoom, 0.0001);
        const top_extent = (rl_camera.offset.y - viewport.y) / zoom;
        const left_extent = (rl_camera.offset.x - viewport.x) / zoom;
        const right_extent = (viewport.x + viewport.width - rl_camera.offset.x) / zoom;
        const bottom_extent = (viewport.y + viewport.height - rl_camera.offset.y) / zoom;
        var min_y = map_rec_ptr.*.y + top_extent;
        var min_x = map_rec_ptr.*.x + left_extent;
        var max_x = map_rec_ptr.*.x + map_rec_ptr.*.width - right_extent;
        var max_y = map_rec_ptr.*.y + map_rec_ptr.*.height - bottom_extent;
        if (min_x > max_x) {
            const centre_x = map_rec_ptr.*.x + (map_rec_ptr.*.width * 0.5) + (left_extent - right_extent) * 0.5;
            min_x = centre_x;
            max_x = centre_x;
        }
        if (min_y > max_y) {
            const centre_y = map_rec_ptr.*.y + (map_rec_ptr.*.height * 0.5) + (top_extent - bottom_extent) * 0.5;
            min_y = centre_y;
            max_y = centre_y;
        }
        rl_camera.target.x = std.math.clamp(rl_camera.target.x, min_x, max_x);
        rl_camera.target.y = std.math.clamp(rl_camera.target.y, min_y, max_y);
        var movement = self.movement;
        movement.target.x = std.math.clamp(movement.target.x, min_x, max_x);
        movement.target.y = std.math.clamp(movement.target.y, min_y, max_y);
        self.rl_camera.target = rl_camera.target;
        self.movement = movement;
    }

    pub fn update(self: *Camera, input_handler_ptr: *InputHandler, opts: struct { target: ?rl.Vector2 = null, map_rec_ptr: ?*rl.Rectangle = null, viewport: ?rl.Rectangle = null, mouse_blocked: bool = false }) void {
        const screen = getScreenDimensions();
        const viewport = opts.viewport orelse rl.Rectangle.init(0, 0, screen.x, screen.y);
        switch (self.state) {
            .Fixed => return,
            .Free => {
                self.updateZoom(input_handler_ptr, opts.mouse_blocked);
                self.updateMovement(input_handler_ptr, opts.mouse_blocked);
                if (self.snap_to_map) {
                    if (opts.map_rec_ptr) |rec_ptr| self.snapToMap(rec_ptr, viewport);
                } else self.updateRotation(input_handler_ptr, opts.mouse_blocked);
                return;
            },
            .Follow => {
                self.updateZoom(input_handler_ptr, opts.mouse_blocked);
                if (opts.target) |t| {
                    self.movement.target = t;
                } else self.movement.target = self.rl_camera.target;
                const diff = self.movement.target.subtract(self.rl_camera.target);
                const diff_scaled = diff.scale(self.movement.lerp_speed);
                self.rl_camera.target = self.rl_camera.target.add(diff_scaled);
                if (opts.map_rec_ptr) |rec_ptr| self.snapToMap(rec_ptr, viewport);
                return;
            },
        }
    }

    fn updateMovement(self: *Camera, input_handler_ptr: *InputHandler, mouse_blocked: bool) void {
        if (self.movement.update_from_click) self.updateMovementFromClick(input_handler_ptr, mouse_blocked);
        if (self.movement.update_from_mouse and !mouse_blocked) self.updateMovementFromScroll(input_handler_ptr);
        if (!self.movement.mouse_pan_active and self.movement.update_from_keyboard) self.updateMovementFromInput(input_handler_ptr);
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
        const diff = self.movement.target.subtract(self.rl_camera.target);
        self.rl_camera.target = self.rl_camera.target.add(diff.scale(self.movement.lerp_speed));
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
    }

    fn updateRotationFromKeyboard(self: *Camera, input_handler_ptr: *InputHandler) void {
        var kb = input_handler_ptr.*.keyboard;
        const rotate_left = kb.activeKeysInclude(&[_]KeyboardKey{.RightBracket}, .{});
        const rotate_right = kb.activeKeysInclude(&[_]KeyboardKey{.LeftBracket}, .{});
        if (rotate_left) self.rotation.target -= self.rotation.speed;
        if (rotate_right) self.rotation.target += self.rotation.speed;
        const rotation_diff = self.rotation.target - self.rl_camera.rotation;
        if (@abs(rotation_diff) > 0.001) {
            self.rl_camera.rotation += rotation_diff * self.rotation.lerp_speed;
        } else self.rl_camera.rotation = self.rotation.target;
    }

    fn updateRotationFromScroll(self: *Camera, input_handler_ptr: *InputHandler) void {
        if (input_handler_ptr.*.mouse.scroll.x == 0 and input_handler_ptr.*.mouse.scroll.y == 0) return;
        const has_rotation_modifier = input_handler_ptr.*.keyboard.activeKeysInclude(&[_]KeyboardKey{ .LeftAlt, .RightAlt }, .{});
        if (has_rotation_modifier) self.rotation.target += invertScroll(&input_handler_ptr.*.mouse.scroll).y * self.rotation.speed;
    }

    pub fn updateZoom(self: *Camera, input_handler_ptr: *InputHandler, mouse_blocked: bool) void {
        if (self.zoom.update_from_mouse and !mouse_blocked) self.updateZoomFromScroll(input_handler_ptr);
        if (self.zoom.update_from_keyboard) self.updateZoomFromInput(input_handler_ptr);
    }

    fn updateZoomFromInput(self: *Camera, input_handler_ptr: *InputHandler) void {
        var kb = input_handler_ptr.*.keyboard;
        const zoom_in = kb.activeKeysInclude(&[_]KeyboardKey{.Equal}, .{});
        const zoom_out = kb.activeKeysInclude(&[_]KeyboardKey{.Minus}, .{});
        if (zoom_in) self.setZoomTarget(self.zoom.target + self.zoom.speed);
        if (zoom_out) self.setZoomTarget(self.zoom.target - self.zoom.speed);
        const zoom_diff = self.zoom.target - self.rl_camera.zoom;
        if (@abs(zoom_diff) > 0.001) {
            self.rl_camera.zoom += zoom_diff * self.zoom.lerp_speed;
        } else self.rl_camera.zoom = self.zoom.target;
    }

    fn updateZoomFromScroll(self: *Camera, input_handler_ptr: *InputHandler) void {
        if (input_handler_ptr.*.mouse.scroll.y == 0 and input_handler_ptr.*.mouse.scroll.x == 0) return;
        if (input_handler_ptr.*.keyboard.activeKeysInclude(&[_]KeyboardKey{ .LeftShift, .RightShift }, .{})) {
            self.setZoomTarget(self.zoom.target + invertScroll(&input_handler_ptr.*.mouse.scroll).x * self.zoom.speed);
            self.rl_camera.zoom = self.zoom.target;
        }
    }
};

const CameraMovement = struct {
    speed: f32 = 32.0,
    target: rl.Vector2,
    lerp_speed: f32 = 0.1,
    mouse_pan_start: rl.Vector2,
    mouse_pan_target: rl.Vector2,
    mouse_pan_active: bool = false,
    update_from_mouse: bool = true,
    update_from_click: bool = true,
    update_from_keyboard: bool = true,
    pub fn init(target: rl.Vector2) CameraMovement {
        return CameraMovement{ .target = target, .mouse_pan_start = target, .mouse_pan_target = target };
    }
};

const CameraRotation = struct {
    speed: f32 = 5.0,
    target: f32 = 0.0,
    lerp_speed: f32 = 0.1,
    update_from_mouse: bool = true,
    update_from_keyboard: bool = true,
};

const CameraState = enum {
    Free,
    Fixed,
    Follow,
    pub fn toSlice(self: CameraState, opts: struct { case: enum { Upper, Lower } = .Upper }) []const u8 {
        const c = opts.case;
        return switch (self) {
            .Free => if (c == .Upper) "Free" else "free",
            .Fixed => if (c == .Upper) "Fixed" else "fixed",
            .Follow => if (c == .Upper) "Follow" else "follow",
        };
    }
};

const CameraZoom = struct {
    min: f32 = 1.0,
    max: f32 = 10.0,
    speed: f32 = 0.1,
    target: f32 = 3.0,
    lerp_speed: f32 = 0.1,
    update_from_mouse: bool = true,
    update_from_keyboard: bool = true,
};
