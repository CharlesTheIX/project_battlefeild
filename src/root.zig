const std = @import("std");
const rl = @import("raylib");
const AssetImage = @import("./lib/assets.zig").AssetImage;
const writeLine = @import("lib/utils.zig").writeLine;
const drawAssetImageTexture = @import("./lib/assets.zig").drawAssetImageTexture;

pub const AppCtx = struct { allocator: std.mem.Allocator, io: std.Io, writer_ptr: *std.Io.Writer, env_map_ptr: *std.process.Environ.Map, shutdown: bool = false };

pub const App = struct {
    ctx_ptr: *AppCtx,
    texture: ?rl.Texture2D = null,

    pub fn deinit(self: *App) void {
        if (self.texture) |texture| rl.unloadTexture(texture);
        self.ctx_ptr.writer_ptr.flush() catch std.debug.print("Failed to flush writer\n", .{});
        rl.closeAudioDevice();
        rl.closeWindow();
    }

    fn draw(self: *App) void {
        rl.beginDrawing();
        rl.clearBackground(.black);
        drawAssetImageTexture(self.texture, .Placeholder, .init(0, 0, 32, 32), .{});
        rl.endDrawing();
    }

    pub fn init(ctx_ptr: *AppCtx) App {
        return App{ .ctx_ptr = ctx_ptr };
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
        // rl.setExitKey(.null);
        rl.initAudioDevice();
        if (self.texture) |texture| rl.unloadTexture(texture);
        const texture_asset = AssetImage.Placeholder.toTexture();
        if (texture_asset) |texture| self.texture = texture;
    }

    pub fn run(self: *App) void {
        while (!rl.windowShouldClose() and !self.ctx_ptr.shutdown) {
            self.update();
            self.draw();
        }
    }

    fn update(self: *App) void {
        _ = self;
    }
};
