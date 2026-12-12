const std = @import("std");
const rl = @import("raylib");
const Dice = @import("lib/dice.zig").Dice;
const _Dev = @import("_dev/root.zig").Dev;
const Sprite = @import("lib/sprite.zig").Sprite;
const Map = @import("lib/map_comps/map.zig").Map;
const Player = @import("lib/player_comps/player.zig").Player;
const Camera = @import("lib/camera_comps/camera.zig").Camera;
const MiniMap = @import("lib/map_comps/mini_map.zig").MiniMap;
const MainHub = @import("lib/main_hub_comps/main_hub.zig").MainHub;
const InputHandler = @import("lib/input_comps/input_handler.zig").InputHandler;
const getScreenDimensions = @import("lib/utils.zig").getScreenDimensions;
const getCustomFont = @import("lib/utils.zig").getCustomFont;
const writeLine = @import("lib/utils.zig").writeLine;

pub const TestApp = @import("test_app.zig").TestApp;

pub const App = struct {
    _dev: _Dev,
    map: Map,
    dice: Dice,
    sprite: Sprite,
    camera: Camera,
    player: Player,
    ctx_ptr: *AppCtx,
    main_hub: MainHub,
    mini_map: MiniMap,
    font: ?rl.Font = null,
    input_handler: InputHandler,

    pub fn deinit(self: *App) void {
        self._dev.deinit();
        self.map.deinit();
        self.dice.deinit();
        self.sprite.deinit();
        self.camera.deinit();
        self.main_hub.deinit();
        self.mini_map.deinit();
        self.input_handler.deinit();
        if (self.font) |font| rl.unloadFont(font);
        rl.closeAudioDevice();
        rl.closeWindow();
    }

    fn draw(self: *App) void {
        rl.beginDrawing();
        rl.clearBackground(.black);
        rl.beginMode2D(self.camera.rl_camera);
        self.map.draw();
        self.player.draw(&self.map);
        self.sprite.draw(&self.map);
        self.map.drawBuildingPreview();
        rl.endMode2D();
        self.map.selection.draw(self.camera.rl_camera);
        self.main_hub.draw(self.font);
        self.mini_map.draw(&self.map, &self.camera);
        self._dev.draw(self);
        rl.endDrawing();
    }

    pub fn init(ctx_ptr: *AppCtx) App {
        const camera = Camera.init(.zero());
        const _dev = _Dev.init(ctx_ptr.*.allocator);
        const dice = Dice.init(ctx_ptr.*.allocator);
        const main_hub = MainHub.init(ctx_ptr.*.allocator);
        const input_handler = InputHandler.init(ctx_ptr.*.allocator);
        const map = Map.init(ctx_ptr.*.allocator, .Map1);
        const sprite = Sprite.init(&map);
        return App{
            .map = map,
            ._dev = _dev,
            .dice = dice,
            .camera = camera,
            .sprite = sprite,
            .ctx_ptr = ctx_ptr,
            .main_hub = main_hub,
            .player = Player.init(&map),
            .mini_map = MiniMap.init(),
            .input_handler = input_handler,
        };
    }

    pub fn parseArgs(self: *App, args_it: *std.process.Args.Iterator) void {
        var args = args_it.*;
        const writer_ptr = self.ctx_ptr.writer_ptr;
        while (args.next()) |arg| writeLine(writer_ptr, arg, .{});
    }

    pub fn load(self: *App) void {
        rl.setConfigFlags(.{ .vsync_hint = true, .window_resizable = true });
        rl.initWindow(1280, 720, "Project Battlefield");
        rl.setTargetFPS(60);
        rl.maximizeWindow();
        self.sprite = Sprite.init(&self.map);
        self.main_hub.resize();
        rl.setExitKey(.null);
        rl.initAudioDevice();
        self.camera.load(&self.map);
        self.mini_map.resize(getScreenDimensions(), &self.map);
        self.font = getCustomFont(self.ctx_ptr.allocator, .{});
        self.sprite.load();
    }

    pub fn run(self: *App) void {
        while (!rl.windowShouldClose() and !self.ctx_ptr.shutdown) {
            self.update();
            self.draw();
        }
    }

    fn update(self: *App) void {
        if (rl.isWindowResized()) {
            const offset = getScreenDimensions().scale(0.5);
            self.main_hub.resize();
            self.camera.resize(offset);
        }
        self.input_handler.update();
        self.mini_map.update(&self.map, &self.camera, &self.input_handler);
        const minimap_mouse_blocked = self.mini_map.mouse_over or self.mini_map.dragging;
        const placing_building = self.main_hub.selected_building != null;
        self.main_hub.update(&self.input_handler, minimap_mouse_blocked);
        const mouse_blocked = self.main_hub.mouse_over or minimap_mouse_blocked;
        const player_active = rl.isWindowFocused() and rl.isCursorOnScreen() and
            self._dev.active_screen == null and !placing_building and self.main_hub.selected_building == null;
        const pointer_tile = self.map.worldToTile(self.input_handler.mouse.getMouseWorldPos(self.camera.rl_camera));
        self.player.update(&self.map, .{
            .direction = Player.keyboardDirection(&self.input_handler.keyboard),
            .pointer_tile = pointer_tile,
            .select = rl.isMouseButtonPressed(.left),
            .move = rl.isMouseButtonPressed(.right),
            .active = player_active,
            .mouse_blocked = mouse_blocked,
        }, rl.getFrameTime());
        const screen = getScreenDimensions();
        const hub_width = @min(self.main_hub.sidebar_rec.width + self.main_hub.main_hub_content.background_rec.width, screen.x);
        const viewport = rl.Rectangle.init(if (self.main_hub.placement == .Left) hub_width else 0, 0, screen.x - hub_width, screen.y);
        const content_mouse_over = self.main_hub.mouse_over and !rl.checkCollisionPointRec(self.input_handler.mouse.pos, self.main_hub.sidebar_rec);
        const player_keyboard_active = self.player.selected and self.player.update_from_keyboard and self.main_hub.selected_building == null;
        self.camera.update(&self.input_handler, .{ .map = &self.map, .viewport = viewport, .mouse_blocked = content_mouse_over or minimap_mouse_blocked, .keyboard_blocked = player_keyboard_active });
        const blocked_recs = [_]rl.Rectangle{ self.main_hub.sidebar_rec, self.main_hub.main_hub_content.background_rec, self.mini_map.background_rec };
        self.map.update(&self.input_handler, &self.camera, &blocked_recs, mouse_blocked, self.main_hub.selected_building, self.main_hub.building_rotated, self.player.selected);
        self.input_handler.mouse.applyCursor();
        self._dev.update(self);
    }
};

pub const AppCtx = struct {
    io: std.Io,
    shutdown: bool = false,
    writer_ptr: *std.Io.Writer,
    allocator: std.mem.Allocator,
    env_map_ptr: *std.process.Environ.Map,
};
