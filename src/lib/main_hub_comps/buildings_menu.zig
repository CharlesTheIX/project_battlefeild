const std = @import("std");
const rl = @import("raylib");
const Draw = @import("../draw.zig").Draw;
const Mouse = @import("../input_handler/root.zig").Mouse;
const BuildingType = @import("../building_comps/building_type.zig").BuildingType;
const getTextWidth = @import("../utils.zig").getTextWidth;

pub const BuildingsMenu = struct {
    allocator: std.mem.Allocator,

    pub fn draw(self: *BuildingsMenu, background_rec_ptr: *rl.Rectangle, pad_ptr: *u8, font: ?rl.Font, close_rec_ptr: *rl.Rectangle, selected: ?BuildingType) void {
        if (background_rec_ptr.*.width <= 0 or background_rec_ptr.*.height <= 0) return;
        const pad_f32: f32 = @floatFromInt(pad_ptr.*);
        Draw.rectangle(background_rec_ptr.*, .{ .color = rl.Color.white.alpha(0.7) });
        rl.beginScissorMode(@intFromFloat(background_rec_ptr.*.x), @intFromFloat(background_rec_ptr.*.y), @intFromFloat(background_rec_ptr.*.width), @intFromFloat(background_rec_ptr.*.height));
        var pos = rl.Vector2.init(background_rec_ptr.*.x + pad_f32, background_rec_ptr.*.y + pad_f32 * 2 + 6);
        Draw.text(self.allocator, font, "Buildings", &pos, .{});
        for (BuildingType.options, 0..) |building, i| {
            const rec = optionRec(background_rec_ptr.*, pad_ptr.*, close_rec_ptr.*, i);
            if (rec.width <= 0 or rec.height <= 0) continue;
            Draw.rectangle(rec, .{ .color = if (selected == building) rl.Color.violet else rl.Color.white });
            const font_size: u8 = 20;
            const label = building.label();
            const text_width = getTextWidth(self.allocator, font, label, font_size);
            var label_pos = rl.Vector2.init(rec.x + (rec.width - text_width) * 0.5, rec.y + (rec.height - font_size) * 0.5);
            Draw.text(self.allocator, font, label, &label_pos, .{ .font_size = font_size, .color = .black });
        }
        const close_rec = close_rec_ptr.*;
        if (close_rec.width > 0 and close_rec.height > 0) {
            Draw.rectangle(close_rec, .{ .color = rl.Color.white });
            const font_size: u8 = 20;
            const text_width = getTextWidth(self.allocator, font, "Close", font_size);
            var close_pos = rl.Vector2.init(close_rec.x + (close_rec.width - text_width) * 0.5, close_rec.y + (close_rec.height - font_size) * 0.5);
            Draw.text(self.allocator, font, "Close", &close_pos, .{ .font_size = font_size, .color = .black });
        }
        rl.endScissorMode();
    }

    pub fn init(allocator: std.mem.Allocator) BuildingsMenu {
        return BuildingsMenu{ .allocator = allocator };
    }

    pub fn optionRec(background_rec: rl.Rectangle, pad: u8, close_rec: rl.Rectangle, index: usize) rl.Rectangle {
        const pad_f32: f32 = @floatFromInt(pad);
        const y = background_rec.y + pad_f32 * 2 + 48 + @as(f32, @floatFromInt(index)) * (32 + pad_f32);
        const height = @min(32, @max(0, close_rec.y - pad_f32 - y));
        return .init(background_rec.x + pad_f32, y, @max(0, background_rec.width - pad_f32 * 2), height);
    }
};
