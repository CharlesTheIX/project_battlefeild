const rl = @import("raylib");

pub const CameraMovement = struct {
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
