pub const CameraRotation = struct {
    speed: f32 = 5.0,
    target: f32 = 0.0,
    lerp_speed: f32 = 0.1,
    update_from_mouse: bool = true,
    update_from_keyboard: bool = true,
};
