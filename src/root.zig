const std = @import("std");
const rl = @import("raylib");
const Map = @import("lib/map.zig").Map;
const Dice = @import("lib/dice.zig").Dice;
const _Dev = @import("_dev/root.zig").Dev;
const Camera = @import("lib/camera.zig").Camera;
const InputHandler = @import("lib/input_handler.zig").InputHandler;
const getScreenDimensions = @import("lib/utils.zig").getScreenDimensions;
const getCustomFont = @import("lib/utils.zig").getCustomFont;
const writeLine = @import("lib/utils.zig").writeLine;

pub const App = struct {
    _dev: _Dev,
    map: Map,
    dice: Dice,
    camera: Camera,
    ctx_ptr: *AppCtx,
    font: ?rl.Font = null,
    input_handler: InputHandler,

    pub fn deinit(self: *App) void {
        self._dev.deinit();
        self.map.deinit();
        self.dice.deinit();
        self.camera.deinit();
        self.input_handler.deinit();
        self.ctx_ptr.writer_ptr.flush() catch std.debug.print("Failed to flush writer\n", .{});
        if (self.font) |font| rl.unloadFont(font);
        rl.closeAudioDevice();
        rl.closeWindow();
    }

    fn draw(self: *App) void {
        rl.beginDrawing();
        rl.clearBackground(.black);
        rl.beginMode2D(self.camera.rl_camera);
        self.map.draw();
        rl.endMode2D();
        self._dev.draw(self);
        rl.endDrawing();
    }

    pub fn init(ctx_ptr: *AppCtx) App {
        const _dev = _Dev.init();
        const map = Map.init(.Map1);
        const camera = Camera.init(.zero());
        const dice = Dice.init(ctx_ptr.allocator);
        const input_handler = InputHandler.init(ctx_ptr.allocator);
        return App{ .ctx_ptr = ctx_ptr, .map = map, .input_handler = input_handler, ._dev = _dev, .camera = camera, .dice = dice };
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
        rl.setExitKey(.null);
        rl.initAudioDevice();
        self.font = getCustomFont(self.ctx_ptr.allocator, .{});
        self.dice.roll(.D6, 20);
        const offset = getScreenDimensions().scale(0.5);
        self.camera.resize(offset);
        if (self.map.init_tile_focus) |tile| {
            self.camera.setMovementTarget(self.map.tileToWorld(tile.add(.init(0.5, 0.5))));
        } else self.camera.setMovementTarget(.zero());
        std.debug.print("Rolled dice: {any}\n", .{self.dice.results});
    }

    pub fn run(self: *App) void {
        while (!rl.windowShouldClose() and !self.ctx_ptr.shutdown) {
            self.update();
            self.draw();
        }
    }

    fn update(self: *App) void {
        if (rl.isWindowResized()) {
            const offset = rl.Vector2.init(@as(f32, @floatFromInt(rl.getScreenWidth())), @as(f32, @floatFromInt(rl.getScreenHeight()))).scale(0.5);
            self.camera.resize(offset);
        }
        self.input_handler.update();
        self._dev.update(self);
        self.camera.update(&self.input_handler, .{});
    }
};

pub const AppCtx = struct {
    io: std.Io,
    shutdown: bool = false,
    writer_ptr: *std.Io.Writer,
    allocator: std.mem.Allocator,
    env_map_ptr: *std.process.Environ.Map,
};
