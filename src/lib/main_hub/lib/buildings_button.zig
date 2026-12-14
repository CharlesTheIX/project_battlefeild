const rl = @import("raylib");
const MainHub = @import("../root.zig").MainHub;
const Mouse = @import("../../input_handler/root.zig").Mouse;
const drawRectangle = @import("../../draw/root.zig").drawRectangle;

pub const BuildingsButton = struct {
    pub fn draw(self: *BuildingsButton, main_hub_ptr: *MainHub, offset_ptr: *rl.Vector2) void {
        const rec = self.getRec(main_hub_ptr, offset_ptr);
        drawRectangle(rec, .{ .color = rl.Color.violet });
    }

    pub fn update(self: *BuildingsButton, main_hub_ptr: *MainHub, offset_ptr: *rl.Vector2, mouse_ptr: *Mouse) void {
        const is_hovered = rl.checkCollisionPointRec(mouse_ptr.*.pos, self.getRec(main_hub_ptr, offset_ptr));
        if (is_hovered) mouse_ptr.*.setCursor(.PointingHand);
        if (is_hovered and rl.isMouseButtonPressed(.left)) main_hub_ptr.*.toggleExpanded();
    }
};
