const std = @import("std");
const writeLine = @import("lib/utils.zig").writeLine;

pub const AppCtx = struct { allocator: std.mem.Allocator, io: std.Io, writer_ptr: *std.Io.Writer, env_map_ptr: *std.process.Environ.Map };

pub const App = struct {
    ctx_ptr: *AppCtx,

    pub fn deinit(self: *App) void {
        self.ctx_ptr.writer_ptr.flush() catch std.debug.print("Failed to flush writer\n", .{});
    }

    pub fn init(ctx_ptr: *AppCtx) App {
        return App{ .ctx_ptr = ctx_ptr };
    }

    pub fn parseArgs(self: *App, args_it: *std.process.Args.Iterator) void {
        var args = args_it.*;
        const writer_ptr = self.ctx_ptr.writer_ptr;
        while (args.next()) |arg| writeLine(writer_ptr, arg, .{});
    }

    pub fn run(self: *App) void {
        const writer_ptr = self.ctx_ptr.writer_ptr;
        writeLine(writer_ptr, "Running app...", .{});
    }
};
