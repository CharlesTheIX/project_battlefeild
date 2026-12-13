const rl = @import("raylib");
const Draw = @import("../draw.zig").Draw;
const MainHub = @import("main_hub.zig").MainHub;
const Mouse = @import("../input_handler/root.zig").Mouse;

pub const BuildingsButton = struct {
    pub fn draw(self: *BuildingsButton, main_hub_ptr: *MainHub, offset_ptr: *rl.Vector2) void {
        const rec = self.getRec(main_hub_ptr, offset_ptr);
        Draw.rectangle(rec, .{ .color = rl.Color.violet });
    }

    pub fn getRec(self: *BuildingsButton, main_hub_ptr: *MainHub, offset_ptr: *rl.Vector2) rl.Rectangle {
        _ = self;
        const expanded = main_hub_ptr.*.expanded;
        const sidebar_rec = main_hub_ptr.*.sidebar_rec;
        var rec = rl.Rectangle.init(sidebar_rec.x + offset_ptr.*.x, sidebar_rec.y + offset_ptr.*.y, 32, 32);
        if (expanded) rec.width = sidebar_rec.width - main_hub_ptr.*.pad * 2;
        return rec;
    }

    pub fn update(self: *BuildingsButton, main_hub_ptr: *MainHub, offset_ptr: *rl.Vector2, mouse_ptr: *Mouse) void {
        const is_hovered = rl.checkCollisionPointRec(mouse_ptr.*.pos, self.getRec(main_hub_ptr, offset_ptr));
        if (is_hovered) mouse_ptr.*.setCursor(.PointingHand);
        if (is_hovered and rl.isMouseButtonPressed(.left)) main_hub_ptr.*.toggleExpanded();
    }
};
