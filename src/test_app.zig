const std = @import("std");
const rl = @import("raylib");
const AppCtx = @import("root.zig").AppCtx;
const Timer = @import("lib/timer/root.zig").Timer;
const drawGrid = @import("lib/draw/root.zig").drawGrid;
const drawCircle = @import("lib/draw/root.zig").drawCircle;
const InputHandler = @import("lib/input_handler/root.zig").InputHandler;
const drawInputHandlerDetails = @import("lib/input_handler/root.zig")._dev.drawInputHandlerDetails;
const getKeyboardActiveKeysInclude = @import("lib/input_handler/root.zig").utils.getKeyboardActiveKeysInclude;
const getScreenDimensions = @import("lib/utils.zig").getScreenDimensions;
const getCustomFont = @import("lib/utils.zig").getCustomFont;
const Map = @import("lib/map/root.zig").Map;
const MiniMap = @import("lib/map/root.zig").MiniMap;
const drawMapDetails = @import("lib/map/root.zig")._dev.drawMapDetails;
const drawMiniMapDetails = @import("lib/map/root.zig")._dev.drawMiniMapDetails;
const drawMapBuildingDetails = @import("lib/map/root.zig")._dev.drawMapBuildingDetails;
const Camera = @import("lib/camera/root.zig").Camera;
const drawCameraDetails = @import("lib/camera/root.zig")._dev.drawCameraDetails;
const Sprite = @import("lib/sprite/root.zig").Sprite;
const drawSpriteDetails = @import("lib/sprite/root.zig")._dev.drawSpriteDetails;
const drawAssetDataDetails = @import("lib/assets/root.zig")._dev.drawAssetDataDetails;
const drawAssetImageDetails = @import("lib/assets/root.zig")._dev.drawAssetImageDetails;
const MessageBox = @import("lib/message_box/root.zig").MessageBox;

pub const TestApp = struct {
    map: Map,
    camera: Camera,
    sprite: Sprite,
    ctx_ptr: *AppCtx,
    mini_map: MiniMap,
    font: ?rl.Font = null,
    input_handler: InputHandler,
    input_timer: Timer = .init(0.1),
    message_box: ?MessageBox = null,

    pub fn deinit(self: *TestApp) void {
        self.mini_map.deinit();
        self.map.deinit();
        if (self.message_box) |*message_box| message_box.deinit();
        self.sprite.deinit();
        self.camera.deinit();
        self.input_handler.deinit();
        if (self.font) |font| rl.unloadFont(font);
        rl.closeAudioDevice();
        rl.closeWindow();
    }

    fn draw(self: *TestApp) void {
        rl.beginDrawing();
        rl.clearBackground(.white);
        const screen_dims = getScreenDimensions();

        rl.beginMode2D(self.camera.rl_camera);
        drawGrid(rl.Rectangle.init(0, 0, screen_dims.x, screen_dims.y), .{ .tile_size = 16, .color = .maroon });
        self.sprite.draw();
        rl.endMode2D();
        if (self.message_box) |*message_box| message_box.draw();

        drawGrid(rl.Rectangle.init(0, 0, screen_dims.x, screen_dims.y), .{ .tile_size = 16, .color = .orange });
        drawCircle(screen_dims.scale(0.5), 2.0, .{ .color = rl.Color.red });
        self.drawDev(); // DEV ONLY
        rl.endDrawing();
    }

    fn drawDev(self: *TestApp) void { // DEV ONLY
        var pos = rl.Vector2.init(16, 16);
        const allocator = self.ctx_ptr.*.allocator;
        drawSpriteDetails(&self.sprite, &pos, allocator, .{ .font = self.font });
        pos.y = 16;
        pos.x += 400;
        drawAssetDataDetails(&pos, allocator, .{ .font = self.font });
        pos.y += 16;
        drawAssetImageDetails(&pos, allocator, .{ .font = self.font });
        pos.y = 16;
        pos.x += 400;
        drawCameraDetails(&self.camera, &pos, allocator, .{ .font = self.font });
        pos.y = 16;
        pos.x += 400;
        drawMapDetails(&self.map, &pos, allocator, .{ .font = self.font });
        pos.y = 16;
        pos.x += 400;
        drawMapBuildingDetails(&self.map, &pos, allocator, .{ .font = self.font });
        pos.y = 16;
        pos.x += 400;
        drawMiniMapDetails(&self.mini_map, &pos, allocator, .{ .font = self.font });
        pos.y = 16;
        pos.x += 400;
        drawInputHandlerDetails(&self.input_handler, &pos, allocator, .{ .font = self.font });
    }

    pub fn init(ctx_ptr: *AppCtx) TestApp {
        const sprite = Sprite.init();
        const mini_map = MiniMap.init();
        const camera = Camera.init(getScreenDimensions().scale(0.5));
        const input_handler = InputHandler.init(ctx_ptr.*.allocator);
        const map = Map.init(ctx_ptr.*.allocator, "map_1");
        return TestApp{
            .map = map,
            .camera = camera,
            .sprite = sprite,
            .ctx_ptr = ctx_ptr,
            .mini_map = mini_map,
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
        self.camera.resize(getScreenDimensions().scale(0.5), .{ .target = self.sprite.pos });
        self.font = getCustomFont(self.ctx_ptr.allocator, .{});
    }

    pub fn run(self: *TestApp) void {
        while (!rl.windowShouldClose() and !self.ctx_ptr.shutdown) {
            if (rl.isWindowResized()) {
                self.camera.resize(getScreenDimensions().scale(0.5), .{ .target = self.sprite.pos });
                if (self.message_box) |*message_box| message_box.resize();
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
        if (self.input_timer.state != .Running) {
            if (getKeyboardActiveKeysInclude(&self.input_handler.keyboard, &.{.Q}, .{})) {
                self.input_timer.start();
                if (self.message_box) |*message_box| {
                    message_box.deinit();
                    self.message_box = null;
                } else {
                    const screen_dims = getScreenDimensions();
                    const message_box = MessageBox.init(self.ctx_ptr.*.allocator, .{ .font = self.font });
                    self.message_box = message_box;
                    if (self.message_box) |*m_box| {
                        const padding = @max(screen_dims.x / 6, 32);
                        m_box.load("Lorem ipsum dolor sit amet, consectetur adipiscing elit.\nLorem ipsum dolor sit amet, consectetur adipiscing elit. Lorem ipsum dolor sit amet, consectetur adipiscing elit. Lorem ipsum dolor sit amet, consectetur adipiscing elit.\nLorem ipsum dolor sit amet, consectetur adipiscing elit. Lorem ipsum dolor sit amet, consectetur adipiscing elit. Lorem ipsum dolor sit amet, consectetur adipiscing elit.\nLorem ipsum dolor sit amet, consectetur adipiscing elit. Lorem ipsum dolor sit amet, consectetur adipiscing elit.", rl.Rectangle.init(padding, screen_dims.y - 242, screen_dims.x - padding * 2, 160));
                        std.debug.print("message_box rec {any}\n", .{m_box.background_rec});
                    }
                }
            }
            self.sprite.update(&self.input_handler, &self.input_timer, delta_time);
        }
        if (self.message_box) |*message_box| {
            if (message_box.update(rl.isKeyPressed(.enter), delta_time)) {
                message_box.deinit();
                self.message_box = null;
            }
        }
    }
};
