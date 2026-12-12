const std = @import("std");
const rl = @import("raylib");
const AppCtx = @import("root.zig").AppCtx;
const Draw = @import("lib/draw.zig").Draw;
const Timer = @import("lib/timer.zig").Timer;
const Sprite = @import("lib/sprite/root.zig").Sprite;
const Camera = @import("lib/camera_comps/camera.zig").Camera;
const InputHandler = @import("lib/input_comps/input_handler.zig").InputHandler;
const getScreenDimensions = @import("lib/utils.zig").getScreenDimensions;
const getCustomFont = @import("lib/utils.zig").getCustomFont;

pub const TestApp = struct {
    camera: Camera,
    sprite: Sprite,
    ctx_ptr: *AppCtx,
    font: ?rl.Font = null,
    input_handler: InputHandler,
    input_timer: Timer = .init(0.1),

    pub fn deinit(self: *TestApp) void {
        self.sprite.deinit();
        self.camera.deinit();
        self.input_handler.deinit();
        if (self.font) |font| rl.unloadFont(font);
        rl.closeAudioDevice();
        rl.closeWindow();
    }

    fn draw(self: *TestApp) void {
        var pos = rl.Vector2.init(16, 16);
        rl.beginDrawing();
        rl.clearBackground(.white);
        const screen_dims = getScreenDimensions();
        self.drawSpriteDetails(&pos);
        rl.beginMode2D(self.camera.rl_camera);
        Draw.grid(rl.Rectangle.init(0, 0, screen_dims.x, screen_dims.y), 32, .orange);
        self.sprite.draw();
        rl.endMode2D();
        rl.endDrawing();
    }

    fn drawSpriteDetails(self: *TestApp, pos_ptr: *rl.Vector2) void {
        const font_size: u8 = 16;
        const font = self.font;
        const color = rl.Color.black.alpha(0.7);
        const allocator = self.ctx_ptr.allocator;
        const font_size_f32 = @as(f32, @floatFromInt(font_size));
        const label = std.fmt.allocPrint(allocator, "{s}", .{"Sprite Details"}) catch "Sprite Details";
        Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
        allocator.free(label);
        pos_ptr.*.y += font_size_f32;
        const state_text = std.fmt.allocPrint(allocator, "-- State: {s}", .{self.sprite.state.toSlice()}) catch "-- State: Unknown";
        Draw.text(allocator, font, state_text, pos_ptr, .{ .font_size = font_size, .color = color });
        allocator.free(state_text);
        pos_ptr.*.y += font_size_f32;
        const direction_text = std.fmt.allocPrint(allocator, "-- Direction: {s}", .{self.sprite.direction.toSlice()}) catch "-- Direction: Unknown";
        Draw.text(allocator, font, direction_text, pos_ptr, .{ .font_size = font_size, .color = color });
        allocator.free(direction_text);
        pos_ptr.*.y += font_size_f32;
        const frame_text = std.fmt.allocPrint(allocator, "-- Frame: {d}", .{self.sprite.current_frame}) catch "-- Frame: Unknown";
        Draw.text(allocator, font, frame_text, pos_ptr, .{ .font_size = font_size, .color = color });
        allocator.free(frame_text);
        pos_ptr.*.y += font_size_f32;
        const position_text = std.fmt.allocPrint(allocator, "-- Position: ({d}, {d})", .{ self.sprite.pos.x, self.sprite.pos.y }) catch "-- Position: Unknown";
        Draw.text(allocator, font, position_text, pos_ptr, .{ .font_size = font_size, .color = color });
        allocator.free(position_text);
    }

    pub fn init(ctx_ptr: *AppCtx) TestApp {
        const sprite = Sprite.init();
        const camera = Camera.init(getScreenDimensions().scale(0.5));
        const input_handler = InputHandler.init(ctx_ptr.*.allocator);
        return TestApp{
            .camera = camera,
            .sprite = sprite,
            .ctx_ptr = ctx_ptr,
            .input_handler = input_handler,
        };
    }

    pub fn load(self: *TestApp) void {
        rl.setConfigFlags(.{ .vsync_hint = true, .window_resizable = true });
        rl.initWindow(1280, 720, "TEST WINDOW");
        rl.setTargetFPS(60);
        rl.maximizeWindow();
        rl.initAudioDevice();
        self.sprite.load("snorelax");
        self.camera.resize(getScreenDimensions().scale(0.5));
        self.camera.setMovementTarget(getScreenDimensions().scale(0.5));
        self.camera.state = .Follow;
        self.font = getCustomFont(self.ctx_ptr.allocator, .{});
    }

    pub fn run(self: *TestApp) void {
        while (!rl.windowShouldClose() and !self.ctx_ptr.shutdown) {
            self.update();
            self.draw();
        }
    }

    pub fn update(self: *TestApp) void {
        const delta_time = rl.getFrameTime();
        self.input_handler.update();
        self.camera.update(&self.input_handler, .{ .target = self.sprite.pos });
        self.input_timer.update(delta_time);
        if (self.input_timer.state != .Running) self.sprite.update(&self.input_handler, &self.input_timer, delta_time);
    }
};
