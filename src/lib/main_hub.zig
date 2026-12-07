const std = @import("std");
const rl = @import("raylib");
const Draw = @import("draw.zig").Draw;
const Mouse = @import("input_comps/mouse.zig").Mouse;
const InputHandler = @import("input_comps/input_handler.zig").InputHandler;
const BuildingType = @import("map_comps/buildings.zig").BuildingType;
const getScreenDimensions = @import("utils.zig").getScreenDimensions;
const getTextWidth = @import("utils.zig").getTextWidth;

pub const MainHub = struct {
    pad: u8 = 8,
    expanded: bool = false,
    mouse_over: bool = false,
    selected_building: ?BuildingType = null,
    building_rotated: bool = false,
    main_hub_content: MainHubContent,
    placement: MainHubPlacement = .Left,
    building_button: BuildingsButton = .{},
    sidebar_rec: rl.Rectangle = .init(0, 0, 0, 0),

    pub fn deinit(self: *MainHub) void {
        _ = self;
    }

    pub fn draw(self: *MainHub, font: ?rl.Font) void {
        Draw.rectangle(self.sidebar_rec, .{ .color = rl.Color.black.alpha(0.7) });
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

    fn toggleExpanded(self: *MainHub) void {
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

pub const MainHubPlacement = enum {
    Left,
    Right,
    pub fn toSlice(self: MainHubPlacement, opts: struct { case: enum { Upper, Lower } = .Upper }) []const u8 {
        const c = opts.case;
        return switch (self) {
            .Left => if (c == .Upper) "Left" else "left",
            .Right => if (c == .Upper) "Right" else "right",
        };
    }
};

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
        if (is_hovered and rl.isMouseButtonPressed(.left)) main_hub_ptr.toggleExpanded();
    }
};

const BuildingsMenu = struct {
    allocator: std.mem.Allocator,

    pub fn draw(self: *BuildingsMenu, background_rec_ptr: *rl.Rectangle, pad_ptr: *u8, font: ?rl.Font, close_rec_ptr: *rl.Rectangle, selected: ?BuildingType) void {
        if (background_rec_ptr.*.width <= 0 or background_rec_ptr.*.height <= 0) return;
        const pad_f32: f32 = @floatFromInt(pad_ptr.*);
        Draw.rectangle(background_rec_ptr.*, .{ .color = rl.Color.black.alpha(0.6) });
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

    fn optionRec(background_rec: rl.Rectangle, pad: u8, close_rec: rl.Rectangle, index: usize) rl.Rectangle {
        const pad_f32: f32 = @floatFromInt(pad);
        const y = background_rec.y + pad_f32 * 2 + 48 + @as(f32, @floatFromInt(index)) * (32 + pad_f32);
        const height = @min(32, @max(0, close_rec.y - pad_f32 - y));
        return .init(background_rec.x + pad_f32, y, @max(0, background_rec.width - pad_f32 * 2), height);
    }
};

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
