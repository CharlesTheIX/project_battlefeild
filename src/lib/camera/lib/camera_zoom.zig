pub const CameraZoom = struct {
    min: f32 = 1.0,
    max: f32 = 10.0,
    speed: f32 = 0.1,
    target: f32 = 3.0,
    lerp_speed: f32 = 0.1,
    update_from_mouse: bool = true,
    update_from_keyboard: bool = true,
};
