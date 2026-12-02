const std = @import("std");
const rl = @import("raylib");
const _Dev = @import("./_dev/root.zig").Dev;
const MapView = @import("./lib/isometric_view.zig").MapView;
const InputHandler = @import("./lib/input_handler.zig").InputHandler;
const writeLine = @import("lib/utils.zig").writeLine;

pub const AppCtx = struct { allocator: std.mem.Allocator, io: std.Io, writer_ptr: *std.Io.Writer, env_map_ptr: *std.process.Environ.Map, shutdown: bool = false };

pub const App = struct {
    _dev: _Dev,
    map: MapView,
    ctx_ptr: *AppCtx,
    input_handler: InputHandler,

    pub fn deinit(self: *App) void {
        self._dev.deinit();
        self.map.deinit();
        self.input_handler.deinit();
        self.ctx_ptr.writer_ptr.flush() catch std.debug.print("Failed to flush writer\n", .{});
        rl.closeAudioDevice();
        rl.closeWindow();
    }

    fn draw(self: *App) void {
        rl.beginDrawing();
        rl.clearBackground(.black);
        self.map.draw();
        self._dev.draw(self);
        rl.endDrawing();
    }

    pub fn init(ctx_ptr: *AppCtx) App {
        const _dev = _Dev.init();
        const map = MapView.init();
        const input_handler = InputHandler.init(ctx_ptr.allocator);
        return App{ .ctx_ptr = ctx_ptr, .map = map, .input_handler = input_handler, ._dev = _dev };
    }

    pub fn parseArgs(self: *App, args_it: *std.process.Args.Iterator) void {
        var args = args_it.*;
        const writer_ptr = self.ctx_ptr.writer_ptr;
        while (args.next()) |arg| writeLine(writer_ptr, arg, .{});
    }

    pub fn load(self: *App) void {
        _ = self;
        rl.setConfigFlags(.{ .vsync_hint = true, .window_resizable = true });
        rl.initWindow(1280, 720, "Project Battlefield");
        rl.setTargetFPS(60);
        rl.maximizeWindow();
        rl.setExitKey(.null);
        rl.initAudioDevice();
    }

    pub fn run(self: *App) void {
        while (!rl.windowShouldClose() and !self.ctx_ptr.shutdown) {
            self.update();
            self.draw();
        }
    }

    fn update(self: *App) void {
        self.input_handler.update();
        self._dev.update(self);
    }
};
