const std = @import("std");
const _app = @import("project_battlefield");
const test_app = @import("project_battlefield").TestApp;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const env_map_ptr = init.environ_map;
    const allocator = init.arena.allocator();
    var args_it = init.minimal.args.iterate();
    _ = args_it.next(); // Ignore the program name argument
    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer = std.Io.File.Writer.init(.stdout(), io, &stdout_buffer);
    var app_ctx = _app.AppCtx{ .allocator = allocator, .io = io, .writer_ptr = &stdout_file_writer.interface, .env_map_ptr = env_map_ptr };

    // var app = _app.App.init(&app_ctx);
    // defer app.deinit();
    // app.parseArgs(&args_it);
    // app.load();
    // app.run();

    var app = test_app.init(&app_ctx);
    defer app.deinit();
    app.load();
    app.run();
}
