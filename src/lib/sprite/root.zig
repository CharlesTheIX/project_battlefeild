const std = @import("std");
const rl = @import("raylib");
const Timer = @import("../timer/root.zig").Timer;
const AssetData = @import("../assets/root.zig").AssetData;
const AssetImage = @import("../assets/root.zig").AssetImage;
const getScreenDimensions = @import("../utils.zig").getScreenDimensions;
const drawTexture = @import("../draw/root.zig").drawTexture;
const drawRectangle = @import("../draw/root.zig").drawRectangle;

const InputHandler = @import("../input_handler/root.zig").InputHandler;
const getKeyboardActiveKeysInclude = @import("../input_handler/root.zig").utils.getKeyboardActiveKeysInclude;

pub const _dev = @import("_dev.zig"); // DEV ONLY
pub const utils = @import("utils.zig");
pub const SpriteData = @import("lib/sprite_data.zig").SpriteData;
pub const SpriteState = @import("lib/sprite_state.zig").SpriteState;
pub const SpriteRecData = @import("lib/sprite_rec_data.zig").SpriteRecData;
pub const SpriteDirection = @import("lib/sprite_direction.zig").SpriteDirection;
pub const SpriteStateData = @import("lib/sprite_state_data.zig").SpriteStateData;
pub const SpriteMovementType = @import("lib/sprite_movement_type.zig").SpriteMovementType;
pub const SpriteDirectionOffsets = @import("lib/sprite_direction_offsets.zig").SpriteDirectionOffsets;

pub const Sprite = struct {
    current_frame: u8 = 0,
    frame_elapsed: f32 = 0,
    pos: rl.Vector2 = .zero(),
    state: SpriteState = .Idle,
    texture: ?rl.Texture = null,
    sprite_data: ?SpriteData = null,
    direction: SpriteDirection = .Down,
    movement_type: SpriteMovementType = .FreeEightFrame,

    movement_active: bool = false,
    sprite_name: []const u8 = "snorelax",
    fn cycleDirection(self: *Sprite) void {
        self.current_frame = 0;
        self.frame_elapsed = 0;
        self.direction = switch (self.direction) {
            .Down => .DownLeft,
            .DownLeft => .Left,
            .Left => .UpLeft,
            .UpLeft => .Up,
            .Up => .UpRight,
            .UpRight => .Right,
            .Right => .DownRight,
            .DownRight => .Down,
        };
    }
    fn cycleFrame(self: *Sprite) void {
        self.frame_elapsed = 0;
        const sprite_frame_count = utils.getSpriteFrameCount(self);
        if (sprite_frame_count) |frame_count| {
            if (frame_count > 0) self.current_frame = (self.current_frame + 1) % frame_count;
        }
    }
    fn cycleSprite(self: *Sprite) void {
        self.state = .Idle;
        self.frame_elapsed = 0;
        self.current_frame = 0;
        self.direction = .Down;
        if (std.mem.eql(u8, self.sprite_name, "snorelax")) {
            self.sprite_name = "gengar";
        } else if (std.mem.eql(u8, self.sprite_name, "gengar")) {
            self.sprite_name = "pikachu";
        } else if (std.mem.eql(u8, self.sprite_name, "pikachu")) {
            self.sprite_name = "smeargle";
        } else if (std.mem.eql(u8, self.sprite_name, "smeargle")) {
            self.sprite_name = "snorelax";
        }
        self.load(self.sprite_name);
    }
    fn cycleState(self: *Sprite) void {
        self.frame_elapsed = 0;
        self.current_frame = 0;
        self.state = switch (self.state) {
            .Idle => .Walk,
            .Walk => .Run,
            .Run => .Rest,
            .Rest => .Idle,
        };
    }

    pub fn deinit(self: *Sprite) void {
        if (self.texture) |tex| rl.unloadTexture(tex);
    }

    pub fn draw(self: *Sprite) void {
        if (self.texture) |tex| {
            const sprite_core_rec = utils.getSpriteRecData(self, .Core);
            if (sprite_core_rec) |core_rec| {
                var src_rec = core_rec;
                const sprite_spritesheet_offset = utils.getSpriteSpritesheetOffset(self);
                if (sprite_spritesheet_offset) |spritesheet_offset| {
                    src_rec.x += spritesheet_offset.x;
                    src_rec.y += spritesheet_offset.y;
                }
                var pos = self.pos;
                const sprite_direction_offset = utils.getSpriteDirectionOffset(self, self.direction);
                if (sprite_direction_offset) |direction_offset| src_rec.y += direction_offset;
                pos.x -= src_rec.width / 2;
                pos.y -= src_rec.height / 2;
                src_rec.x += @as(f32, @floatFromInt(self.current_frame)) * core_rec.width;
                const dest_rec = rl.Rectangle.init(pos.x, pos.y, src_rec.width, src_rec.height);
                drawTexture(tex, dest_rec, src_rec, .{});
                drawRectangle(dest_rec, .{ .color = rl.Color.red.alpha(0.5) });
            }
        }
    }

    pub fn init() Sprite {
        return Sprite{};
    }

    pub fn load(self: *Sprite, sprite_name: []const u8) void {
        if (self.texture) |tex| rl.unloadTexture(tex);
        const asset_data = AssetData.fromSlice(sprite_name);
        const asset_image = AssetImage.fromSlice(sprite_name);
        self.sprite_name = sprite_name;
        const texture = asset_image.toTexture();
        const sprite_data = asset_data.toSpriteData();
        if (sprite_data) |sd| {
            if (texture) |tex| {
                self.texture = tex;
                self.sprite_data = sd;
            } else @panic("Unable to get sprite texture");
        } else @panic("Unable to get sprite data");

        var pos = getScreenDimensions().scale(0.5);
        const sprite_focus_offset = utils.getSpriteFocusOffset(self);
        if (sprite_focus_offset) |focus_offset| pos = pos.add(focus_offset);
        self.pos = pos;
    }

    pub fn update(self: *Sprite, input_handler_ptr: *InputHandler, timer_ptr: *Timer, delta_time: f32) void {
        if (getKeyboardActiveKeysInclude(&input_handler_ptr.*.keyboard, &.{.U}, .{})) self.movement_active = !self.movement_active;
        if (self.movement_active) {
            self.updateMovement(input_handler_ptr);
            self.updateFrame(delta_time);
        } else {
            if (getKeyboardActiveKeysInclude(&input_handler_ptr.*.keyboard, &.{.Y}, .{})) self.cycleState();
            if (getKeyboardActiveKeysInclude(&input_handler_ptr.*.keyboard, &.{.I}, .{})) self.cycleSprite();
            if (getKeyboardActiveKeysInclude(&input_handler_ptr.*.keyboard, &.{.Space}, .{})) self.cycleFrame();
            if (getKeyboardActiveKeysInclude(&input_handler_ptr.*.keyboard, &.{.Enter}, .{})) self.cycleDirection();
        }
        if (getKeyboardActiveKeysInclude(&input_handler_ptr.*.keyboard, &.{ .I, .U, .Y, .Space, .Enter }, .{ .filter = .Or })) timer_ptr.*.start();
    }

    fn updateMovement(self: *Sprite, input_handler_ptr: *InputHandler) void {
        var movement = rl.Vector2.init(0, 0);
        const previous_state = self.state;
        if (getKeyboardActiveKeysInclude(&input_handler_ptr.*.keyboard, &.{.W}, .{})) movement.y -= 1;
        if (getKeyboardActiveKeysInclude(&input_handler_ptr.*.keyboard, &.{.S}, .{})) movement.y += 1;
        if (getKeyboardActiveKeysInclude(&input_handler_ptr.*.keyboard, &.{.A}, .{})) movement.x -= 1;
        if (getKeyboardActiveKeysInclude(&input_handler_ptr.*.keyboard, &.{.D}, .{})) movement.x += 1;
        movement = movement.normalize();
        if (movement.length() > 0) {
            if (getKeyboardActiveKeysInclude(&input_handler_ptr.*.keyboard, &.{.LeftShift}, .{})) {
                self.state = .Run;
                movement = movement.scale(2);
            } else self.state = .Walk;
            const new_direction = SpriteDirection.fromVector2(movement);
            if (new_direction) |dir| self.direction = dir;
            self.pos = self.pos.add(movement);
        } else self.state = .Idle;
        if (self.state != previous_state) {
            self.current_frame = 0;
            self.frame_elapsed = 0;
        }
    }

    fn updateFrame(self: *Sprite, delta_time: f32) void {
        const sprite_frame_duration = utils.getSpriteFrameDuration(self);
        if (sprite_frame_duration) |frame_duration| {
            const sprite_frame_count = utils.getSpriteFrameCount(self);
            if (sprite_frame_count) |frame_count| {
                std.debug.assert(frame_duration > 0 and frame_count > 0);
                self.frame_elapsed += delta_time;
                while (self.frame_elapsed >= frame_duration) {
                    self.frame_elapsed -= frame_duration;
                    self.current_frame = (self.current_frame + 1) % frame_count;
                }
            }
        }
    }
};
