const std = @import("std");
const rl = @import("raylib");
const MouseClick = @import("./mouse.zig").MouseClick;
const KeyboardKey = @import("./keyboard.zig").KeyboardKey;
const InputHandler = @import("./input_handler.zig").InputHandler;
const invertScroll = @import("./utils.zig").invertScroll;
const rotateVector = @import("./utils.zig").rotateVector;

// Camera -------------------------------------------------------------------------------------------------------------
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
        const zoom = CameraZoom.init();
        const rotation = CameraRotation.init();
        const movement = CameraMovement.init(.zero());
        const rl_camera = rl.Camera2D{ .zoom = zoom.target, .offset = offset, .rotation = rotation.target, .target = movement.target };
        return Camera{ .zoom = zoom, .rotation = rotation, .movement = movement, .rl_camera = rl_camera };
    }

    const CameraUpdateOpts = struct { target: ?rl.Vector2 = null, map_rect_ptr: ?*rl.Rectangle = null };
    pub fn update(self: *Camera, input_handler_ptr: *InputHandler, opts: CameraUpdateOpts) void {
        switch (self.state) {
            .Fixed => return,
            .Free => {
                self.zoom.update(&self.rl_camera, input_handler_ptr);
                self.movement.update(&self.rl_camera, input_handler_ptr);
                if (self.snap_to_map) {
                    if (opts.map_rect_ptr) |rect_ptr| snapCameraToMap(self, rect_ptr);
                } else self.rotation.update(&self.rl_camera, input_handler_ptr);
                return;
            },
            .Follow => {
                self.zoom.update(&self.rl_camera, input_handler_ptr);
                if (opts.target) |t| {
                    self.movement.target = t;
                } else self.movement.target = self.rl_camera.target;
                const diff = self.movement.target.subtract(self.rl_camera.target);
                const diff_scaled = diff.scale(self.movement.lerp_speed);
                self.rl_camera.target = self.rl_camera.target.add(diff_scaled);
                if (opts.map_rect_ptr) |rect_ptr| snapCameraToMap(self, rect_ptr);
                return;
            },
        }
    }
};

const CameraState = enum { Free, Fixed, Follow };

pub fn resizeCameraOffset(camera_ptr: *Camera, offset: rl.Vector2) void {
    camera_ptr.*.rl_camera.offset = offset;
}

pub fn setCameraState(camera_ptr: *Camera, state: CameraState) void {
    camera_ptr.*.state = state;
}

pub fn snapCameraToMap(camera_ptr: *Camera, map_rect_ptr: *rl.Rectangle) void {
    if (!camera_ptr.*.snap_to_map) return;
    const rl_camera_ptr = &camera_ptr.*.rl_camera;
    const zoom = @max(rl_camera_ptr.*.zoom, 0.0001);
    const screen_w = @as(f32, @floatFromInt(rl.getScreenWidth()));
    const screen_h = @as(f32, @floatFromInt(rl.getScreenHeight()));
    const top_extent = rl_camera_ptr.*.offset.y / zoom;
    const left_extent = rl_camera_ptr.*.offset.x / zoom;
    const right_extent = (screen_w - rl_camera_ptr.*.offset.x) / zoom;
    const bottom_extent = (screen_h - rl_camera_ptr.*.offset.y) / zoom;
    var min_y = map_rect_ptr.*.y + top_extent;
    var min_x = map_rect_ptr.*.x + left_extent;
    var max_x = map_rect_ptr.*.x + map_rect_ptr.*.width - right_extent;
    var max_y = map_rect_ptr.*.y + map_rect_ptr.*.height - bottom_extent;
    if (min_x > max_x) {
        const center_x = map_rect_ptr.*.x + (map_rect_ptr.*.width * 0.5);
        min_x = center_x;
        max_x = center_x;
    }
    if (min_y > max_y) {
        const center_y = map_rect_ptr.*.y + (map_rect_ptr.*.height * 0.5);
        min_y = center_y;
        max_y = center_y;
    }
    rl_camera_ptr.*.target.x = std.math.clamp(rl_camera_ptr.*.target.x, min_x, max_x);
    rl_camera_ptr.*.target.y = std.math.clamp(rl_camera_ptr.*.target.y, min_y, max_y);
    const movement_ptr = &camera_ptr.*.movement;
    movement_ptr.target.x = std.math.clamp(movement_ptr.target.x, min_x, max_x);
    movement_ptr.target.y = std.math.clamp(movement_ptr.target.y, min_y, max_y);
}

// Camera Movement ---------------------------------------------------------------------------------------------------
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
    pub fn deinit(self: *CameraMovement) void {
        _ = self;
    }
    pub fn init(target: rl.Vector2) CameraMovement {
        return CameraMovement{ .target = target, .mouse_pan_start = target, .mouse_pan_target = target };
    }
    pub fn update(self: *CameraMovement, rl_camera_ptr: *rl.Camera2D, input_handler_ptr: *InputHandler) void {
        if (self.update_from_click) self.updateFromClick(rl_camera_ptr, input_handler_ptr);
        if (self.update_from_mouse) self.updateFromScroll(rl_camera_ptr, input_handler_ptr);
        if (!self.mouse_pan_active and self.update_from_keyboard) self.updateFromInput(rl_camera_ptr, input_handler_ptr);
    }
    fn updateFromClick(self: *CameraMovement, rl_camera_ptr: *rl.Camera2D, input_handler_ptr: *InputHandler) void {
        var mouse = input_handler_ptr.*.mouse;
        const middle_click_active = mouse.activeClicksInclude(&[_]MouseClick{.Middle}, .{});
        if (middle_click_active) {
            const mouse_pos = mouse.pos;
            if (!self.mouse_pan_active) {
                self.mouse_pan_active = true;
                self.mouse_pan_start = mouse_pos;
                self.mouse_pan_target = rl_camera_ptr.*.target;
            } else {
                var delta = mouse_pos.subtract(self.mouse_pan_start);
                delta = rotateVector(delta, -rl_camera_ptr.*.rotation);
                self.target = self.mouse_pan_target.subtract(delta.scale(1.0 / rl_camera_ptr.*.zoom));
            }
        } else self.mouse_pan_active = false;
        const diff = self.target.subtract(rl_camera_ptr.*.target);
        rl_camera_ptr.*.target = rl_camera_ptr.*.target.add(diff.scale(self.lerp_speed));
    }
    fn updateFromInput(self: *CameraMovement, rl_camera_ptr: *rl.Camera2D, input_handler_ptr: *InputHandler) void {
        self.speed = 32.0;
        var movement = rl.Vector2.zero();
        var kb = input_handler_ptr.*.keyboard;
        if (kb.activeKeysInclude(&[_]KeyboardKey{ .LeftShift, .RightShift }, .{})) self.speed *= 4;
        if (kb.activeKeysInclude(&[_]KeyboardKey{ .W, .Up }, .{})) movement.y -= 1;
        if (kb.activeKeysInclude(&[_]KeyboardKey{ .A, .Left }, .{})) movement.x -= 1;
        if (kb.activeKeysInclude(&[_]KeyboardKey{ .S, .Down }, .{})) movement.y += 1;
        if (kb.activeKeysInclude(&[_]KeyboardKey{ .D, .Right }, .{})) movement.x += 1;
        if (movement.x == 0 and movement.y == 0) return;
        movement = rotateVector(movement, -rl_camera_ptr.*.rotation);
        movement = movement.normalize();
        movement = movement.scale(self.speed * self.lerp_speed / rl_camera_ptr.*.zoom);
        self.target = self.target.add(movement);
    }
    fn updateFromScroll(self: *CameraMovement, rl_camera_ptr: *rl.Camera2D, input_handler_ptr: *InputHandler) void {
        var kb = input_handler_ptr.*.keyboard;
        if (kb.activeKeysInclude(&[_]KeyboardKey{ .LeftShift, .RightShift }, .{})) return;
        var movement = invertScroll(&input_handler_ptr.*.mouse.scroll);
        movement = rotateVector(movement, -rl_camera_ptr.*.rotation);
        movement = movement.scale(self.speed * self.lerp_speed / rl_camera_ptr.*.zoom);
        self.target = self.target.add(movement);
    }
};

pub fn setCameraMovementTarget(camera_ptr: *Camera, target: rl.Vector2) void {
    camera_ptr.*.movement.target = target;
    camera_ptr.*.rl_camera.target = target;
    camera_ptr.*.movement.mouse_pan_start = target;
    camera_ptr.*.movement.mouse_pan_target = target;
}

// Camera Rotation ---------------------------------------------------------------------------------------------------
const CameraRotation = struct {
    speed: f32 = 5.0,
    target: f32 = 0.0,
    lerp_speed: f32 = 0.1,
    update_from_mouse: bool = true,
    update_from_keyboard: bool = true,
    pub fn deinit(self: *CameraRotation) void {
        _ = self;
    }
    pub fn init() CameraRotation {
        return CameraRotation{};
    }
    pub fn update(self: *CameraRotation, rl_camera_ptr: *rl.Camera2D, input_handler_ptr: *InputHandler) void {
        if (self.update_from_mouse) self.updateFromScroll(input_handler_ptr);
        if (self.update_from_keyboard) self.updateFromKeyboard(rl_camera_ptr, input_handler_ptr);
    }
    fn updateFromKeyboard(self: *CameraRotation, rl_camera_ptr: *rl.Camera2D, input_handler_ptr: *InputHandler) void {
        var kb = input_handler_ptr.*.keyboard;
        const rotate_left = kb.activeKeysInclude(&[_]KeyboardKey{.RightBracket}, .{});
        const rotate_right = kb.activeKeysInclude(&[_]KeyboardKey{.LeftBracket}, .{});
        if (rotate_left) self.target -= self.speed;
        if (rotate_right) self.target += self.speed;
        const rotation_diff = self.target - rl_camera_ptr.*.rotation;
        if (@abs(rotation_diff) > 0.001) {
            rl_camera_ptr.*.rotation += rotation_diff * self.lerp_speed;
        } else rl_camera_ptr.*.rotation = self.target;
    }
    fn updateFromScroll(self: *CameraRotation, input_handler_ptr: *InputHandler) void {
        if (input_handler_ptr.*.mouse.scroll.x == 0 and input_handler_ptr.*.mouse.scroll.y == 0) return;
        const has_rotation_modifier = input_handler_ptr.*.keyboard.activeKeysInclude(&[_]KeyboardKey{ .LeftAlt, .RightAlt }, .{});
        if (has_rotation_modifier) self.target += invertScroll(&input_handler_ptr.*.mouse.scroll).y * self.speed;
    }
};

pub fn setCameraRotationTarget(camera_rotation_ptr: *CameraRotation, target: f32) void {
    camera_rotation_ptr.*.target = target;
}

// Camera Zoom -----------------------------------------------------------------------------------------------------
const CameraZoom = struct {
    min: f32 = 1.0,
    max: f32 = 10.0,
    speed: f32 = 0.1,
    target: f32 = 3.0,
    lerp_speed: f32 = 0.1,
    update_from_mouse: bool = true,
    update_from_keyboard: bool = true,
    pub fn deinit(self: *CameraZoom) void {
        _ = self;
    }
    pub fn init() CameraZoom {
        return CameraZoom{};
    }
    pub fn update(self: *CameraZoom, rl_camera_ptr: *rl.Camera2D, input_handler_ptr: *InputHandler) void {
        if (self.update_from_mouse) self.updateFromScroll(rl_camera_ptr, input_handler_ptr);
        if (self.update_from_keyboard) self.updateFromInput(rl_camera_ptr, input_handler_ptr);
    }
    fn updateFromInput(self: *CameraZoom, rl_camera_ptr: *rl.Camera2D, input_handler_ptr: *InputHandler) void {
        var kb = input_handler_ptr.*.keyboard;
        const zoom_in = kb.activeKeysInclude(&[_]KeyboardKey{.Equal}, .{});
        const zoom_out = kb.activeKeysInclude(&[_]KeyboardKey{.Minus}, .{});
        if (zoom_in) setCameraZoomTarget(self, self.target + self.speed);
        if (zoom_out) setCameraZoomTarget(self, self.target - self.speed);
        const zoom_diff = self.target - rl_camera_ptr.*.zoom;
        if (@abs(zoom_diff) > 0.001) {
            rl_camera_ptr.*.zoom += zoom_diff * self.lerp_speed;
        } else rl_camera_ptr.*.zoom = self.target;
    }
    fn updateFromScroll(self: *CameraZoom, rl_camera_ptr: *rl.Camera2D, input_handler_ptr: *InputHandler) void {
        if (input_handler_ptr.*.mouse.scroll.y == 0 and input_handler_ptr.*.mouse.scroll.x == 0) return;
        if (input_handler_ptr.*.keyboard.activeKeysInclude(&[_]KeyboardKey{ .LeftShift, .RightShift }, .{})) {
            setCameraZoomTarget(self, self.target + invertScroll(&input_handler_ptr.*.mouse.scroll).x * self.speed);
            rl_camera_ptr.*.zoom = self.target;
        }
    }
};

pub fn setCameraZoomTarget(camera_zoom_ptr: *CameraZoom, target: f32) void {
    camera_zoom_ptr.*.target = std.math.clamp(target, camera_zoom_ptr.*.min, camera_zoom_ptr.*.max);
}
