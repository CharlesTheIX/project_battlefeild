const std = @import("std");
const rl = @import("raylib");
const Draw = @import("draw.zig").Draw;
const Timer = @import("timer.zig").Timer;
const Mouse = @import("input_comps/mouse.zig").Mouse;
const InputHandler = @import("input_comps/input_handler.zig").InputHandler;
const getScreenDimensions = @import("utils.zig").getScreenDimensions;

pub const MainHub = struct {
    pad: u8 = 8,
    expanded: bool = false,
    mouse_over: bool = false,
    input_timer: Timer = .init(0.3),
    expand_button: ExpandButton = .{},
    placement: MainHubPlacement = .Left,
    main_hub_content: MainHubContent = .{},
    background_rec: rl.Rectangle = .init(0, 0, 0, 0),

    pub fn deinit(self: *MainHub) void {
        _ = self;
    }

    pub fn draw(self: *MainHub) void {
        Draw.rectangle(self.background_rec, .{ .color = rl.Color.black.alpha(0.7) });
        const pad_f32: f32 = @as(f32, @floatFromInt(self.pad));
        var pos = rl.Vector2.init(pad_f32, pad_f32 * 2);
        self.expand_button.draw(self, &pos);
        pos.y += 32 + pad_f32;
    }

    pub fn init() MainHub {
        return MainHub{};
    }

    pub fn resize(self: *MainHub) void {
        var bg_width: f32 = 48;
        const screen = getScreenDimensions();
        if (self.expanded) bg_width = @max(@as(f32, @divFloor(screen.x, 8)), 100);
        const bg_x = if (self.placement == .Right) screen.x - bg_width else 0;
        const bg_rec = rl.Rectangle.init(bg_x, 0, bg_width, screen.y);
        self.background_rec = bg_rec;
    }

    fn toggleExpanded(self: *MainHub) void {
        self.expanded = !self.expanded;
        self.resize();
    }

    pub fn update(self: *MainHub, input_handler_ptr: *InputHandler) void {
        const mouse_pos = input_handler_ptr.*.mouse.pos;
        self.input_timer.update(rl.getFrameTime());
        if (input_handler_ptr.*.keyboard.activeKeysInclude(&.{.M}, .{})) {
            if (self.input_timer.state == .Running) return;
            self.toggleExpanded();
            self.input_timer.start();
        }
        if (rl.checkCollisionPointRec(mouse_pos, self.background_rec)) {
            self.mouse_over = true;
            const pad_f32: f32 = @as(f32, @floatFromInt(self.pad));
            var pos = rl.Vector2.init(pad_f32, pad_f32 * 2);
            self.expand_button.update(self, &pos, &input_handler_ptr.*.mouse, &self.input_timer);
        } else self.mouse_over = false;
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

pub const ExpandButton = struct {
    pub fn draw(self: *ExpandButton, main_hub_ptr: *MainHub, offset_ptr: *rl.Vector2) void {
        const rec = self.getRec(main_hub_ptr, offset_ptr);
        Draw.rectangle(rec, .{ .color = rl.Color.white });
    }

    pub fn getRec(self: *ExpandButton, main_hub_ptr: *MainHub, offset_ptr: *rl.Vector2) rl.Rectangle {
        _ = self;
        const expanded = main_hub_ptr.*.expanded;
        const background_rec = main_hub_ptr.*.background_rec;
        var rec = rl.Rectangle.init(background_rec.x + offset_ptr.*.x, background_rec.y + offset_ptr.*.y, 32, 32);
        if (expanded) rec.width = background_rec.width - main_hub_ptr.*.pad * 2;
        return rec;
    }

    pub fn update(self: *ExpandButton, main_hub_ptr: *MainHub, offset_ptr: *rl.Vector2, mouse_ptr: *Mouse, input_timer_ptr: *Timer) void {
        const is_hovered = rl.checkCollisionPointRec(mouse_ptr.*.pos, self.getRec(main_hub_ptr, offset_ptr));
        if (is_hovered) mouse_ptr.*.setCursor(.PointingHand);
        if (input_timer_ptr.*.state == .Running) return;
        if (is_hovered and mouse_ptr.*.activeClicksInclude(&.{.Left}, .{})) {
            input_timer_ptr.*.start();
            main_hub_ptr.toggleExpanded();
        }
    }
};

pub const MainHubContent = struct {
    pub fn draw(self: *MainHubContent) void {
        _ = self;
    }

    pub fn deinit(self: MainHubContent) void {
        _ = self;
    }

    pub fn init() MainHubContent {
        return MainHubContent{};
    }

    pub fn update(self: *MainHubContent) void {
        _ = self;
    }
};
