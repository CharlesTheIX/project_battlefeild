const std = @import("std");
const rl = @import("raylib");
const AppCtx = @import("root.zig").AppCtx;
const Draw = @import("lib/draw.zig").Draw;
const Timer = @import("lib/timer.zig").Timer;
const Camera = @import("lib/camera/root.zig").Camera;
const Sprite = @import("lib/sprite/root.zig").Sprite;
const InputHandler = @import("lib/input_comps/input_handler.zig").InputHandler;
const getScreenDimensions = @import("lib/utils.zig").getScreenDimensions;
const getCustomFont = @import("lib/utils.zig").getCustomFont;
const drawSpriteDetails = @import("lib/sprite/root.zig")._dev.drawSpriteDetails;
const drawAssetDataDetails = @import("lib/assets/root.zig")._dev.drawAssetDataDetails;
const drawAssetImageDetails = @import("lib/assets/root.zig")._dev.drawAssetImageDetails;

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
        const allocator = self.ctx_ptr.*.allocator;
        rl.beginDrawing();
        rl.clearBackground(.white);

        drawSpriteDetails(&self.sprite, &pos, allocator, .{ .font = self.font });
        pos.y = 16;
        pos.x += 400;
        drawAssetDataDetails(&pos, allocator, .{ .font = self.font });
        pos.y += 16;
        drawAssetImageDetails(&pos, allocator, .{ .font = self.font });

        const screen_dims = getScreenDimensions();
        rl.beginMode2D(self.camera.rl_camera);
        Draw.grid(rl.Rectangle.init(0, 0, screen_dims.x, screen_dims.y), 16, .maroon);
        self.sprite.draw();
        rl.endMode2D();
        Draw.grid(rl.Rectangle.init(0, 0, screen_dims.x, screen_dims.y), 16, .orange);
        Draw.circle(screen_dims.scale(0.5), 2.0, rl.Color.red, .{});
        rl.endDrawing();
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
        self.camera.state = .Follow;
        self.camera.resize(self.sprite.pos);
        self.camera.setMovementTarget(self.sprite.pos);
        self.font = getCustomFont(self.ctx_ptr.allocator, .{});
    }

    pub fn run(self: *TestApp) void {
        while (!rl.windowShouldClose() and !self.ctx_ptr.shutdown) {
            if (rl.isWindowResized()) {
                self.camera.resize(self.sprite.pos);
                self.camera.setMovementTarget(self.sprite.pos);
            }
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
