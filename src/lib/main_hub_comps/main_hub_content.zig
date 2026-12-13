const std = @import("std");
const rl = @import("raylib");
const Mouse = @import("../input_handler/root.zig").Mouse;
const BuildingsMenu = @import("buildings_menu.zig").BuildingsMenu;
const BuildingType = @import("../building_comps/building_type.zig").BuildingType;

pub const MainHubContent = struct {
    allocator: std.mem.Allocator,
    buildings_menu: BuildingsMenu,
    background_rec: rl.Rectangle = .init(0, 0, 0, 0),

    pub fn draw(self: *MainHubContent, pad_ptr: *u8, font: ?rl.Font, selected: ?BuildingType) void {
        var rec = self.background_rec;
        if (rec.width <= 0 or rec.height <= 0) return;
        var close_rec = self.getCloseRec(pad_ptr.*);
        self.buildings_menu.draw(&rec, pad_ptr, font, &close_rec, selected);
    }

    fn getCloseRec(self: *MainHubContent, pad: u8) rl.Rectangle {
        const pad_f32: f32 = @floatFromInt(pad);
        const width = @max(0, self.background_rec.width - pad_f32 * 2);
        const height = @min(32, @max(0, self.background_rec.height - pad_f32 * 2));
        return .init(self.background_rec.x + pad_f32, self.background_rec.y + self.background_rec.height - pad_f32 - height, width, height);
    }

    pub fn init(allocator: std.mem.Allocator) MainHubContent {
        const buildings_menu = BuildingsMenu.init(allocator);
        return MainHubContent{ .allocator = allocator, .buildings_menu = buildings_menu };
    }

    pub fn update(self: *MainHubContent, pad: u8, mouse: *Mouse, selected: *?BuildingType, rotated: *bool, pressed: bool) bool {
        const close_rec = self.getCloseRec(pad);
        const hovered = close_rec.width > 0 and close_rec.height > 0 and rl.checkCollisionPointRec(mouse.pos, close_rec);
        if (hovered) mouse.setCursor(.PointingHand);
        if (hovered and pressed) {
            selected.* = null;
            rotated.* = false;
            return true;
        }
        for (BuildingType.options, 0..) |building, i| {
            const rec = BuildingsMenu.optionRec(self.background_rec, pad, close_rec, i);
            if (rec.width <= 0 or rec.height <= 0 or !rl.checkCollisionPointRec(mouse.pos, rec)) continue;
            mouse.setCursor(.PointingHand);
            if (pressed) {
                selected.* = building;
                rotated.* = false;
            }
            break;
        }
        return false;
    }
};
