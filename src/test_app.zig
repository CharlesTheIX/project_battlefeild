const std = @import("std");
const rl = @import("raylib");
const AppCtx = @import("root.zig").AppCtx;
const Draw = @import("lib/draw.zig").Draw;
const Timer = @import("lib/timer.zig").Timer;
const Camera = @import("lib/camera_comps/camera.zig").Camera;
const AssetData = @import("lib/asset_comps/asset_data.zig").AssetData;
const AssetImage = @import("lib/asset_comps/asset_image.zig").AssetImage;
const SpriteData = @import("lib/asset_comps/sprite_data.zig").SpriteData;
const InputHandler = @import("lib/input_comps/input_handler.zig").InputHandler;
const getScreenDimensions = @import("lib/utils.zig").getScreenDimensions;
const SpriteStateData = @import("lib/asset_comps/sprite_data.zig").SpriteStateData;
const getCustomFont = @import("lib/utils.zig").getCustomFont;

pub const TestApp = struct {
    camera: Camera,
    ctx_ptr: *AppCtx,
    sprite: TestSprite,
    font: ?rl.Font = null,
    input_handler: InputHandler,
    input_timer: Timer = .init(0.1),

    pub fn deinit(self: *TestApp) void {
        self.sprite.deinit();
        self.camera.deinit();
        self.input_handler.deinit();
        if (self.font) |font| rl.unloadFont(font);
        rl.closeAudioDevice();
        rl.closeWindow();
    }

    fn draw(self: *TestApp) void {
        var pos = rl.Vector2.init(16, 16);
        rl.beginDrawing();
        rl.clearBackground(.white);
        const screen_dims = getScreenDimensions();
        self.drawSpriteDetails(&pos);
        rl.beginMode2D(self.camera.rl_camera);
        Draw.grid(rl.Rectangle.init(0, 0, screen_dims.x, screen_dims.y), 32, .orange);
        self.sprite.draw();
        rl.endMode2D();
        rl.endDrawing();
    }

    fn drawSpriteDetails(self: *TestApp, pos_ptr: *rl.Vector2) void {
        const font_size: u8 = 16;
        const font = self.font;
        const color = rl.Color.black.alpha(0.7);
        const allocator = self.ctx_ptr.allocator;
        const font_size_f32 = @as(f32, @floatFromInt(font_size));
        const label = std.fmt.allocPrint(allocator, "{s}", .{"Sprite Details"}) catch "Sprite Details";
        Draw.text(allocator, font, label, pos_ptr, .{ .font_size = font_size, .color = color });
        allocator.free(label);
        pos_ptr.*.y += font_size_f32;
        const state_text = std.fmt.allocPrint(allocator, "-- State: {s}", .{self.sprite.state.toSlice()}) catch "-- State: Unknown";
        Draw.text(allocator, font, state_text, pos_ptr, .{ .font_size = font_size, .color = color });
        allocator.free(state_text);
        pos_ptr.*.y += font_size_f32;
        const direction_text = std.fmt.allocPrint(allocator, "-- Direction: {s}", .{self.sprite.direction.toSlice()}) catch "-- Direction: Unknown";
        Draw.text(allocator, font, direction_text, pos_ptr, .{ .font_size = font_size, .color = color });
        allocator.free(direction_text);
        pos_ptr.*.y += font_size_f32;
        const frame_text = std.fmt.allocPrint(allocator, "-- Frame: {d}", .{self.sprite.current_frame}) catch "-- Frame: Unknown";
        Draw.text(allocator, font, frame_text, pos_ptr, .{ .font_size = font_size, .color = color });
        allocator.free(frame_text);
        pos_ptr.*.y += font_size_f32;
        const position_text = std.fmt.allocPrint(allocator, "-- Position: ({d}, {d})", .{ self.sprite.pos.x, self.sprite.pos.y }) catch "-- Position: Unknown";
        Draw.text(allocator, font, position_text, pos_ptr, .{ .font_size = font_size, .color = color });
        allocator.free(position_text);
    }

    pub fn init(ctx_ptr: *AppCtx) TestApp {
        const camera = Camera.init(getScreenDimensions().scale(0.5));
        const input_handler = InputHandler.init(ctx_ptr.*.allocator);
        const sprite = TestSprite.init();
        return TestApp{
            .camera = camera,
            .ctx_ptr = ctx_ptr,
            .sprite = sprite,
            .input_handler = input_handler,
        };
    }

    pub fn load(self: *TestApp) void {
        rl.setConfigFlags(.{ .vsync_hint = true, .window_resizable = true });
        rl.initWindow(1280, 720, "TEST WINDOW");
        rl.setTargetFPS(60);
        rl.maximizeWindow();
        rl.initAudioDevice();
        self.sprite.load("snorelax");
        self.camera.resize(getScreenDimensions().scale(0.5));
        self.camera.setMovementTarget(getScreenDimensions().scale(0.5));
        self.camera.state = .Follow;
        self.font = getCustomFont(self.ctx_ptr.allocator, .{});
    }

    pub fn run(self: *TestApp) void {
        while (!rl.windowShouldClose() and !self.ctx_ptr.shutdown) {
            self.update();
            self.draw();
        }
    }

    pub fn update(self: *TestApp) void {
        const delta_time = rl.getFrameTime();
        self.input_handler.update();
        self.camera.update(&self.input_handler, .{ .target = self.sprite.pos });
        self.input_timer.update(delta_time);
        if (self.input_timer.state != .Running) self.sprite.update(&self.input_handler, &self.input_timer, delta_time);
    }
};

const TestSpriteState = enum {
    Idle,
    Walk,
    Run,
    Rest,
    pub fn toSlice(self: TestSpriteState) []const u8 {
        return switch (self) {
            .Idle => "Idle",
            .Walk => "Walk",
            .Run => "Run",
            .Rest => "Rest",
        };
    }
};

const TestSpriteDirection = enum {
    Up,
    Down,
    Left,
    Right,
    UpLeft,
    UpRight,
    DownLeft,
    DownRight,
    pub fn fromVector2(v: rl.Vector2) ?TestSpriteDirection {
        if (v.x == 0 and v.y < 0) return .Up;
        if (v.x == 0 and v.y > 0) return .Down;
        if (v.x < 0 and v.y == 0) return .Left;
        if (v.x > 0 and v.y == 0) return .Right;
        if (v.x < 0 and v.y < 0) return .UpLeft;
        if (v.x > 0 and v.y < 0) return .UpRight;
        if (v.x < 0 and v.y > 0) return .DownLeft;
        if (v.x > 0 and v.y > 0) return .DownRight;
        return null;
    }
    pub fn toSlice(self: TestSpriteDirection) []const u8 {
        return switch (self) {
            .Up => "Up",
            .Down => "Down",
            .Left => "Left",
            .Right => "Right",
            .UpLeft => "UpLeft",
            .UpRight => "UpRight",
            .DownLeft => "DownLeft",
            .DownRight => "DownRight",
        };
    }
};

const TestSpriteMovementType = enum {
    FreeFourFrame,
    FreeEightFrame,
    Tiled,
    pub fn fromSlice(s: []const u8) ?TestSpriteMovementType {
        if (std.mem.eql(u8, s, "Tiled")) return .Tiled;
        if (std.mem.eql(u8, s, "FreeFourFrame")) return .FreeFourFrame;
        if (std.mem.eql(u8, s, "FreeEightFrame")) return .FreeEightFrame;
    }
    pub fn toSlice(self: TestSpriteMovementType) []const u8 {
        return switch (self) {
            .Tiled => "Tiled",
            .FreeFourFrame => "FreeFourFrame",
            .FreeEightFrame => "FreeEightFrame",
        };
    }
};

const TestSprite = struct {
    current_frame: u8 = 0,
    frame_elapsed: f32 = 0,
    pos: rl.Vector2 = .zero(),
    texture: ?rl.Texture = null,
    state: TestSpriteState = .Idle,
    sprite_data: ?SpriteData = null,
    direction: TestSpriteDirection = .Down,
    movement_type: TestSpriteMovementType = .FreeEightFrame,

    movement_active: bool = false,
    sprite_name: []const u8 = "snorelax",
    fn cycleDirection(self: *TestSprite) void {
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
    fn cycleFrame(self: *TestSprite) void {
        self.frame_elapsed = 0;
        const frame_count = self.getFrameCount();
        if (frame_count > 0) self.current_frame = (self.current_frame + 1) % frame_count;
    }
    fn cycleSprite(self: *TestSprite) void {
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
    fn cycleState(self: *TestSprite) void {
        self.frame_elapsed = 0;
        self.current_frame = 0;
        self.state = switch (self.state) {
            .Idle => .Walk,
            .Walk => .Run,
            .Run => .Rest,
            .Rest => .Idle,
        };
    }

    pub fn deinit(self: *TestSprite) void {
        if (self.texture) |tex| rl.unloadTexture(tex);
    }

    pub fn draw(self: *TestSprite) void {
        if (self.texture) |tex| {
            const state_data = self.getStateData();
            if (state_data) |sd| {
                const core_rec = sd.rec_data.core;
                if (core_rec) |cr| {
                    var src_rec = cr;
                    const spritesheet_offset = sd.spritesheet_offset;
                    if (spritesheet_offset) |so| {
                        src_rec.x += so.x;
                        src_rec.y += so.y;
                    }
                    var pos = self.pos;
                    const direction_offset = self.getDirectionOffset(sd);
                    src_rec.y += direction_offset;
                    pos.x -= src_rec.width / 2;
                    pos.y -= src_rec.height / 2;
                    src_rec.x += @as(f32, @floatFromInt(self.current_frame)) * cr.width;
                    const dest_rec = rl.Rectangle.init(pos.x, pos.y, src_rec.width, src_rec.height);
                    Draw.texture(tex, dest_rec, src_rec, .{});
                }
            }
        }
    }

    fn getDirectionOffset(self: *TestSprite, state_data: SpriteStateData) f32 {
        const core_rec = state_data.rec_data.core;
        if (core_rec) |cr| {
            var multiplier: u8 = 0;
            const frame_height = cr.height;
            switch (self.direction) {
                .Down => multiplier = 0,
                .DownRight => multiplier = 1,
                .Right => multiplier = 2,
                .UpRight => multiplier = 3,
                .Up => multiplier = 4,
                .UpLeft => multiplier = 5,
                .Left => multiplier = 6,
                .DownLeft => multiplier = 7,
            }
            return frame_height * @as(f32, multiplier);
        } else return 0;
    }

    fn getFrameCount(self: *TestSprite) u8 {
        if (self.getStateData()) |sd| return sd.frame_count orelse 0;
        return 0;
    }

    fn getStateData(self: *TestSprite) ?SpriteStateData {
        if (self.sprite_data) |sd| {
            return switch (self.state) {
                .Run => sd.run,
                .Idle => sd.idle,
                .Walk => sd.walk,
                .Rest => sd.rest,
            };
        }
        return null;
    }

    pub fn init() TestSprite {
        return TestSprite{};
    }

    pub fn load(self: *TestSprite, sprite_name: []const u8) void {
        if (self.texture) |tex| rl.unloadTexture(tex);
        const asset_data = AssetData.fromSlice(sprite_name) orelse @panic("Invalid asset data");
        const asset_image = AssetImage.fromSlice(sprite_name) orelse @panic("Invalid asset image");
        self.sprite_name = sprite_name;
        const texture = asset_image.toTexture();
        const sprite_data = asset_data.toSpriteData();
        if (sprite_data) |sd| {
            if (texture) |tex| {
                self.texture = tex;
                self.sprite_data = sd;
            } else @panic("Unable to get sprite texture");
        } else @panic("Unable to get sprite data");
        self.pos = getScreenDimensions().scale(0.5);
    }

    pub fn update(self: *TestSprite, input_handler_ptr: *InputHandler, timer_ptr: *Timer, delta_time: f32) void {
        var kb = input_handler_ptr.*.keyboard;
        if (kb.activeKeysInclude(&.{.U}, .{})) self.movement_active = !self.movement_active;
        if (self.movement_active) {
            self.updateMovement(input_handler_ptr);
            self.updateFrame(delta_time);
        } else {
            if (kb.activeKeysInclude(&.{.Y}, .{})) self.cycleState();
            if (kb.activeKeysInclude(&.{.I}, .{})) self.cycleSprite();
            if (kb.activeKeysInclude(&.{.Space}, .{})) self.cycleFrame();
            if (kb.activeKeysInclude(&.{.Enter}, .{})) self.cycleDirection();
        }
        if (kb.activeKeysInclude(&.{ .I, .U, .Y, .Space, .Enter }, .{ .filter = .Or })) timer_ptr.*.start();
    }

    fn updateMovement(self: *TestSprite, input_handler_ptr: *InputHandler) void {
        var kb = input_handler_ptr.*.keyboard;
        var movement = rl.Vector2.init(0, 0);
        const previous_state = self.state;
        if (kb.activeKeysInclude(&.{.W}, .{})) movement.y -= 1;
        if (kb.activeKeysInclude(&.{.S}, .{})) movement.y += 1;
        if (kb.activeKeysInclude(&.{.A}, .{})) movement.x -= 1;
        if (kb.activeKeysInclude(&.{.D}, .{})) movement.x += 1;
        movement = movement.normalize();
        if (movement.length() > 0) {
            if (kb.activeKeysInclude(&.{.LeftShift}, .{})) {
                self.state = .Run;
                movement = movement.scale(2);
            } else self.state = .Walk;
            const new_direction = TestSpriteDirection.fromVector2(movement);
            if (new_direction) |dir| self.direction = dir;
            self.pos = self.pos.add(movement);
        } else self.state = .Idle;
        if (self.state != previous_state) {
            self.current_frame = 0;
            self.frame_elapsed = 0;
        }
    }

    fn updateFrame(self: *TestSprite, delta_time: f32) void {
        if (self.getStateData()) |sd| {
            if (sd.frame_duration) |frame_duration| {
                if (sd.frame_count) |frame_count| {
                    std.debug.assert(frame_duration > 0 and frame_count > 0);
                    self.frame_elapsed += delta_time;
                    while (self.frame_elapsed >= frame_duration) {
                        self.frame_elapsed -= frame_duration;
                        self.current_frame = (self.current_frame + 1) % frame_count;
                    }
                }
            }
        }
    }
};
