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

const Draw = @import("lib/draw.zig").Draw;
const Timer = @import("lib/timer.zig").Timer;
const AssetData = @import("lib/asset_comps/asset_data.zig").AssetData;
const AssetImage = @import("lib/asset_comps/asset_image.zig").AssetImage;
const SpriteData = @import("lib/asset_comps/sprite_data.zig").SpriteData;
const SpriteStateData = @import("lib/asset_comps/sprite_data.zig").SpriteStateData;

const TestDirection = enum {
    Up,
    Down,
    Left,
    Right,
    UpLeft,
    UpRight,
    DownLeft,
    DownRight,
    pub fn toSlice(self: TestDirection) []const u8 {
        return switch (self) {
            .Up => "Up",
            .Down => "Down",
            .Left => "Left",
            .Right => "Right",
            .UpLeft => "UpLeft",
            .UpRight => "UpRight",
            .DownLeft => "DownLeft",
            .DownRight => "DownRight",
        };
    }
};

const TestSpriteState = enum {
    Idle,
    Walk,
    Run,
    Rest,
    pub fn toSlice(self: TestSpriteState) []const u8 {
        return switch (self) {
            .Idle => "Idle",
            .Walk => "Walk",
            .Run => "Run",
            .Rest => "Rest",
        };
    }
};

const TestSprite = struct {
    current_frame: u8 = 0,
    texture: ?rl.Texture = null,
    state: TestSpriteState = .Idle,
    sprite_data: ?SpriteData = null,
    direction: TestDirection = .Down,

    fn cycleDirection(self: *TestSprite) void {
        self.direction = switch (self.direction) {
            .Down => .DownLeft,
            .DownLeft => .Left,
            .Left => .UpLeft,
            .UpLeft => .Up,
            .Up => .UpRight,
            .UpRight => .Right,
            .Right => .DownRight,
            .DownRight => .Down,
        };
    }

    fn cycleFrame(self: *TestSprite) void {
        const frame_count = self.getFrameCount();
        if (frame_count > 0) self.current_frame = (self.current_frame + 1) % frame_count;
    }

    fn cycleState(self: *TestSprite) void {
        std.debug.print("Cycling state from {}\n", .{self.state});
        self.state = switch (self.state) {
            .Idle => .Walk,
            .Walk => .Run,
            .Run => .Rest,
            .Rest => .Idle,
        };
    }

    pub fn deinit(self: *TestSprite) void {
        if (self.texture) |tex| rl.unloadTexture(tex);
    }

    pub fn draw(self: *TestSprite) void {
        if (self.texture) |tex| {
            const state_data = self.getStateData();
            if (state_data) |sd| {
                const core_rec = sd.rec_data.core;
                if (core_rec) |cr| {
                    var src_rec = cr;
                    var centre = getScreenDimensions().scale(0.5);
                    const spritesheet_offset = sd.spritesheet_offset;
                    if (spritesheet_offset) |so| {
                        src_rec.x += so.x;
                        src_rec.y += so.y;
                    }
                    const direction_offset = self.getDirectionOffset(sd);
                    src_rec.y += direction_offset;
                    centre.x -= src_rec.width / 2;
                    centre.y -= src_rec.height / 2;
                    src_rec.x += @as(f32, @floatFromInt(self.current_frame)) * cr.width;
                    const dest_rec = rl.Rectangle.init(centre.x, centre.y, src_rec.width, src_rec.height);
                    Draw.texture(tex, dest_rec, src_rec, .{});
                }
            }
        }
    }

    fn getDirectionOffset(self: *TestSprite, state_data: SpriteStateData) f32 {
        const core_rec = state_data.rec_data.core;
        if (core_rec) |cr| {
            var multiplier: u8 = 0;
            const frame_height = cr.height;
            switch (self.direction) {
                .Down => multiplier = 0,
                .DownRight => multiplier = 1,
                .Right => multiplier = 2,
                .UpRight => multiplier = 3,
                .Up => multiplier = 4,
                .UpLeft => multiplier = 5,
                .Left => multiplier = 6,
                .DownLeft => multiplier = 7,
            }
            return frame_height * @as(f32, multiplier);
        } else return 0;
    }

    fn getFrameCount(self: *TestSprite) u8 {
        if (self.getStateData()) |sd| return sd.frame_count orelse 0;
        return 0;
    }

    fn getStateData(self: *TestSprite) ?SpriteStateData {
        if (self.sprite_data) |sd| {
            return switch (self.state) {
                .Run => sd.run,
                .Idle => sd.idle,
                .Walk => sd.walk,
                .Rest => sd.rest,
            };
        }
        return null;
    }

    pub fn init() TestSprite {
        return TestSprite{};
    }

    pub fn load(self: *TestSprite) void {
        const asset_data: AssetData = .Sprite1;
        const asset_image: AssetImage = .Sprite1;
        const texture = asset_image.toTexture();
        const sprite_data = asset_data.toSpriteData();
        if (sprite_data) |sd| {
            if (texture) |tex| {
                self.texture = tex;
                self.sprite_data = sd;
            } else @panic("Unable to get sprite texture");
        } else @panic("Unable to get sprite data");
    }

    pub fn update(self: *TestSprite, input_handler_ptr: *InputHandler, timer_ptr: *Timer) void {
        var keyboard = input_handler_ptr.*.keyboard;
        if (keyboard.activeKeysInclude(&.{.S}, .{})) self.cycleState();
        if (keyboard.activeKeysInclude(&.{.Space}, .{})) self.cycleFrame();
        if (keyboard.activeKeysInclude(&.{.Enter}, .{})) self.cycleDirection();

        if (keyboard.activeKeysInclude(&.{ .S, .Space, .Enter }, .{ .filter = .Or })) timer_ptr.*.start();
    }
};

pub const TestApp = struct {
    camera: Camera,
    ctx_ptr: *AppCtx,
    sprite: TestSprite,
    font: ?rl.Font = null,
    input_handler: InputHandler,
    input_timer: Timer = .init(0.3),

    pub fn deinit(self: *TestApp) void {
        self.sprite.deinit();
        self.camera.deinit();
        self.input_handler.deinit();
        if (self.font) |font| rl.unloadFont(font);
        rl.closeAudioDevice();
        rl.closeWindow();
    }

    fn draw(self: *TestApp) void {
        const allocator = self.ctx_ptr.allocator;
        const font = self.font;
        rl.beginDrawing();
        rl.clearBackground(.black);
        var pos = rl.Vector2.init(32, 32);
        const title_text = std.fmt.allocPrint(allocator, "Test App", .{}) catch "Test App";
        Draw.text(allocator, font, title_text, &pos, .{});
        allocator.free(title_text);
        pos.y += 48;
        const label = std.fmt.allocPrint(allocator, "Label: {s}", .{"Sprite Details"}) catch "Label: Unknown";
        Draw.text(allocator, font, label, &pos, .{});
        allocator.free(label);
        pos.y += 32;
        const state_text = std.fmt.allocPrint(allocator, "-- State: {s}", .{self.sprite.state.toSlice()}) catch "-- State: Unknown";
        Draw.text(allocator, font, state_text, &pos, .{});
        allocator.free(state_text);
        pos.y += 32;
        const direction_text = std.fmt.allocPrint(allocator, "-- Direction: {s}", .{self.sprite.direction.toSlice()}) catch "-- Direction: Unknown";
        Draw.text(allocator, font, direction_text, &pos, .{});
        allocator.free(direction_text);
        pos.y += 32;
        const frame_text = std.fmt.allocPrint(allocator, "-- Frame: {d}", .{self.sprite.current_frame}) catch "-- Frame: Unknown";
        Draw.text(allocator, font, frame_text, &pos, .{});
        allocator.free(frame_text);
        rl.beginMode2D(self.camera.rl_camera);
        self.sprite.draw();
        rl.endMode2D();
        rl.endDrawing();
    }

    pub fn init(ctx_ptr: *AppCtx) TestApp {
        const camera = Camera.init(.zero());
        const input_handler = InputHandler.init(ctx_ptr.*.allocator);
        const sprite = TestSprite.init();
        return TestApp{
            .camera = camera,
            .ctx_ptr = ctx_ptr,
            .sprite = sprite,
            .input_handler = input_handler,
        };
    }

    pub fn load(self: *TestApp) void {
        rl.setConfigFlags(.{ .vsync_hint = true, .window_resizable = true });
        rl.initWindow(1280, 720, "TEST WINDOW");
        rl.setTargetFPS(60);
        rl.maximizeWindow();
        rl.initAudioDevice();
        self.font = getCustomFont(self.ctx_ptr.allocator, .{});
        self.sprite.load();
    }

    pub fn run(self: *TestApp) void {
        while (!rl.windowShouldClose() and !self.ctx_ptr.shutdown) {
            self.update();
            self.draw();
        }
    }

    pub fn update(self: *TestApp) void {
        self.input_handler.update();
        self.camera.update(&self.input_handler, .{});
        self.input_timer.update(rl.getFrameTime());
        if (self.input_timer.state == .Running) return;
        self.sprite.update(&self.input_handler, &self.input_timer);
    }
};
