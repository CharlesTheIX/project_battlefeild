const std = @import("std");

const WriteLineOpts = struct { new_line: bool = true };
pub fn writeLine(writer_ptr: *std.Io.Writer, content: []const u8, opts: WriteLineOpts) void {
    writer_ptr.writeAll(content) catch std.debug.print("Failed to write content\n", .{});
    if (opts.new_line) writer_ptr.writeAll("\n") catch std.debug.print("Failed to write new line\n", .{});
    writer_ptr.flush() catch std.debug.print("Failed to flush writer\n", .{});
}
