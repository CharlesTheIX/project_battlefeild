const std = @import("std");
const rl = @import("raylib");

const Mouse = @import("../input_handler/root.zig").Mouse;
const InputHandler = @import("../input_handler/root.zig").InputHandler;

const BuildingType = @import("../building_comps/building_type.zig").BuildingType;

const getScreenDimensions = @import("../utils.zig").getScreenDimensions;
const getTextWidth = @import("../utils.zig").getTextWidth;
const drawRectangle = @import("../draw/root.zig").drawRectangle;

pub const _dev = @import("_dev.zig"); // DEV ONLY
pub const utils = @import("utils.zig");
pub const BuildingsMenu = @import("lib/buildings_menu.zig").BuildingsMenu;
pub const MainHubContent = @import("lib/main_hub_content.zig").MainHubContent;
pub const BuildingsButton = @import("lib/buildings_button.zig").BuildingsButton;
pub const MainHubPlacement = @import("lib/main_hub_placement.zig").MainHubPlacement;

pub const MainHub = struct {
    pad: u8 = 8,
    expanded: bool = false,
    mouse_over: bool = false,
    building_rotated: bool = false,
    main_hub_content: MainHubContent,
    placement: MainHubPlacement = .Left,
    building_button: BuildingsButton = .{},
    selected_building: ?BuildingType = null,
    sidebar_rec: rl.Rectangle = .init(0, 0, 0, 0),

    pub fn deinit(self: *MainHub) void {
        _ = self;
    }

    pub fn draw(self: *MainHub, font: ?rl.Font) void {
        drawRectangle(self.sidebar_rec, .{ .color = rl.Color.white.alpha(0.7) });
        const pad_f32: f32 = @as(f32, @floatFromInt(self.pad));
        var pos = rl.Vector2.init(pad_f32, pad_f32 * 2);
        self.building_button.draw(self, &pos);
        if (self.expanded) self.main_hub_content.draw(&self.pad, font, self.selected_building);
    }

    pub fn init(allocator: std.mem.Allocator) MainHub {
        const main_hub_content = MainHubContent.init(allocator);
        return MainHub{ .main_hub_content = main_hub_content };
    }

    pub fn resize(self: *MainHub) void {
        const sidebar_width: f32 = 48;
        const screen = getScreenDimensions();
        const bg_x = if (self.placement == .Right) screen.x - sidebar_width else 0;
        const content_width = if (self.expanded) @min(256, @max(0, screen.x - sidebar_width)) else 0;
        const content_x = if (self.placement == .Right) bg_x - content_width else sidebar_width;
        self.sidebar_rec = .init(bg_x, 0, sidebar_width, screen.y);
        self.main_hub_content.background_rec = .init(content_x, 0, content_width, screen.y);
    }

    pub fn toggleExpanded(self: *MainHub) void {
        self.expanded = !self.expanded;
        self.resize();
    }

    pub fn update(self: *MainHub, input_handler_ptr: *InputHandler, mouse_blocked: bool) void {
        const mouse_pos = input_handler_ptr.*.mouse.pos;
        const was_over_content = self.expanded and rl.checkCollisionPointRec(mouse_pos, self.main_hub_content.background_rec);
        if (rl.isWindowFocused()) {
            self.updateBuildingControls(rl.isMouseButtonPressed(.right), rl.isKeyPressed(.r));
        }
        if (rl.isKeyPressed(.m)) self.toggleExpanded();
        if (!mouse_blocked and rl.checkCollisionPointRec(mouse_pos, self.sidebar_rec)) {
            const pad_f32: f32 = @as(f32, @floatFromInt(self.pad));
            var pos = rl.Vector2.init(pad_f32, pad_f32 * 2);
            self.building_button.update(self, &pos, &input_handler_ptr.*.mouse);
        } else if (!mouse_blocked and self.expanded and was_over_content) {
            if (self.main_hub_content.update(self.pad, &input_handler_ptr.*.mouse, &self.selected_building, &self.building_rotated, rl.isMouseButtonPressed(.left))) self.toggleExpanded();
        }
        var mouse_over = false;
        if (was_over_content) mouse_over = true;
        if (rl.checkCollisionPointRec(mouse_pos, self.sidebar_rec)) mouse_over = true;
        if (self.expanded and rl.checkCollisionPointRec(mouse_pos, self.main_hub_content.background_rec)) mouse_over = true;
        self.mouse_over = mouse_over;
    }

    fn updateBuildingControls(self: *MainHub, cancel: bool, rotate: bool) void {
        if (cancel) {
            self.selected_building = null;
            self.building_rotated = false;
        } else if (self.selected_building != null and rotate) {
            self.building_rotated = !self.building_rotated;
        }
    }
};
