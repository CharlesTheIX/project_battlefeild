const std = @import("std");
const rl = @import("raylib");
const drawText = @import("../draw/root.zig").drawText;
const getTextWidth = @import("../utils.zig").getTextWidth;
const drawRectangle = @import("../draw/root.zig").drawRectangle;

pub const _dev = @import("_dev.zig"); //DEV ONLY
pub const utils = @import("utils.zig");

pub const MessageBox = struct {
    font: ?rl.Font,
    font_size: u8 = 32,
    page_index: usize = 0,
    color: rl.Color = .white,
    lines: ?[][]const u8 = null,
    content: ?[]const u8 = null,
    allocator: std.mem.Allocator,
    pages: ?[][]const []const u8 = null,
    background_rec: ?rl.Rectangle = null,
    padding: rl.Vector2 = .init(16, 16),

    pub fn deinit(self: *MessageBox) void {
        self.freePages();
    }

    pub fn draw(self: *MessageBox) void {
        if (self.background_rec) |background| {
            drawRectangle(background, .{ .color = .black });
            if (self.pages) |pages| {
                if (self.page_index >= pages.len) return;
                var text_pos = rl.Vector2.init(background.x + self.padding.x, background.y + self.padding.y);
                for (pages[self.page_index]) |line| {
                    drawText(self.allocator, self.font, line, &text_pos, .{ .color = self.color, .font_size = self.font_size });
                    text_pos.y += @floatFromInt(self.font_size);
                }
            }
        }
    }

    fn freePages(self: *MessageBox) void {
        if (self.pages) |pages| self.allocator.free(pages);
        if (self.lines) |lines| self.allocator.free(lines);
        self.pages = null;
        self.lines = null;
        self.page_index = 0;
    }

    pub fn init(allocator: std.mem.Allocator, opts: struct { font: ?rl.Font, color: rl.Color = .white }) MessageBox {
        return MessageBox{ .allocator = allocator, .font = opts.font, .color = opts.color };
    }

    pub fn load(self: *MessageBox, content: []const u8, background_rec: rl.Rectangle) void {
        self.content = content;
        self.background_rec = background_rec;
        self.paginate();
    }

    // Lines are slices of content, and pages are slices of lines, so content must outlive the pages.
    fn paginate(self: *MessageBox) void {
        self.freePages();
        const content = self.content orelse return;
        const background = self.background_rec orelse return;
        const line_width = background.width - self.padding.x * 2;
        const page_height = background.height - self.padding.y * 2;
        const line_height: f32 = @floatFromInt(@max(self.font_size, 1));
        const lines_per_page: usize = @intFromFloat(@max(page_height / line_height, 1));

        var lines: std.ArrayList([]const u8) = .empty;
        const has_newlines = std.mem.indexOfScalar(u8, content, '\n') != null;
        var segments = std.mem.splitScalar(u8, content, '\n');
        while (segments.next()) |segment| {
            var line_start: usize = 0;
            var line_end: usize = 0;
            var word_start: usize = 0;
            var words_it = std.mem.splitScalar(u8, segment, ' ');
            while (words_it.next()) |word| {
                const word_end = word_start + word.len;
                defer word_start = word_end + 1;
                if (word.len == 0) continue;
                if (line_end > line_start) {
                    if (getTextWidth(self.allocator, self.font, segment[line_start..word_end], self.font_size) <= line_width) {
                        line_end = word_end;
                        continue;
                    }
                    lines.append(self.allocator, segment[line_start..line_end]) catch @panic("Failed to store message box line");
                }
                line_start = word_start;
                line_end = word_end;
            }
            if (line_end > line_start or has_newlines) lines.append(self.allocator, segment[line_start..line_end]) catch @panic("Failed to store message box line");
        }

        const page_lines = lines.toOwnedSlice(self.allocator) catch @panic("Failed to store message box lines");
        const page_count = (page_lines.len + lines_per_page - 1) / lines_per_page;
        const pages = self.allocator.alloc([]const []const u8, page_count) catch @panic("Failed to store message box pages");
        for (pages, 0..) |*page, i| {
            const start = i * lines_per_page;
            page.* = page_lines[start..@min(start + lines_per_page, page_lines.len)];
        }
        self.lines = page_lines;
        self.pages = pages;
    }

    pub fn resize(self: *MessageBox) void {
        _ = self;
    }

    // Returns true when the owner should close the message box.
    pub fn update(self: *MessageBox, advance: bool) bool {
        if (!advance) return false;
        const pages = self.pages orelse return false;
        if (pages.len == 0 or self.page_index >= pages.len - 1) return true;
        self.page_index += 1;
        return false;
    }
};
