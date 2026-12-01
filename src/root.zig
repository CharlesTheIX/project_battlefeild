const std = @import("std");
const rl = @import("raylib");
const AssetImage = @import("./lib/assets.zig").AssetImage;
const writeLine = @import("lib/utils.zig").writeLine;

pub const AppCtx = struct { allocator: std.mem.Allocator, io: std.Io, writer_ptr: *std.Io.Writer, env_map_ptr: *std.process.Environ.Map, shutdown: bool = false };

pub const App = struct {
    ctx_ptr: *AppCtx,
    texture: ?rl.Texture2D = null,

    pub fn deinit(self: *App) void {
        if (self.texture) |texture| rl.unloadTexture(texture);
        self.ctx_ptr.writer_ptr.flush() catch std.debug.print("Failed to flush writer\n", .{});
    }

    pub fn init(ctx_ptr: *AppCtx) App {
        var texture_2d: ?rl.Texture2D = null;
        const texture_asset = AssetImage.Placeholder.toTexture();
        if (texture_asset) |texture| texture_2d = texture;
        return App{ .ctx_ptr = ctx_ptr, .texture = texture_2d };
    }

    pub fn parseArgs(self: *App, args_it: *std.process.Args.Iterator) void {
        var args = args_it.*;
        const writer_ptr = self.ctx_ptr.writer_ptr;
        while (args.next()) |arg| writeLine(writer_ptr, arg, .{});
    }

    pub fn run(self: *App) void {
        rl.setConfigFlags(.{ .vsync_hint = true, .window_resizable = true });
        rl.initWindow(1280, 720, "Project Battlefield");
        defer rl.closeWindow();
        rl.setTargetFPS(60);
        rl.maximizeWindow();
        rl.setExitKey(.null);
        rl.initAudioDevice();
        while (!rl.windowShouldClose() and !self.ctx_ptr.shutdown) {
            self.update();
            self.draw();
        }
    }

    fn update(self: *App) void {
        _ = self;
    }

    fn draw(self: *App) void {
        rl.beginDrawing();
        rl.clearBackground(.black);
        if (self.texture) |texture| rl.drawTexturePro(texture, .init(0, 0, 32, 32), .init(32, 32, 32, 32), .zero(), 0.0, .white);
        rl.endDrawing();
    }
};
