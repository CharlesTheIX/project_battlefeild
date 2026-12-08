const std = @import("std");
const rl = @import("raylib");
const Map = @import("../map_comps/map.zig").Map;
const Keyboard = @import("../input_comps/keyboard.zig").Keyboard;

pub const Player = struct {
    tile: rl.Vector2 = .zero(),
    selected: bool = false,
    movement_mode: MovementMode = .CardinalFree,
    update_from_keyboard: bool = true,
    update_from_click: bool = true,
    speed: f32 = 4,
    destination: ?rl.Vector2 = null,
    step_elapsed: f32 = 0,
    last_direction: rl.Vector2 = .zero(),

    pub const MovementMode = enum {
        CardinalFree,
        CardinalTiled,
        EightDirectionalFree,
    };

    pub const Input = struct {
        direction: rl.Vector2 = .zero(),
        pointer_tile: ?rl.Vector2 = null,
        select: bool = false,
        move: bool = false,
        active: bool = true,
        mouse_blocked: bool = false,
    };

    pub fn init(map: *const Map) Player {
        var player = Player{};
        player.load(map);
        return player;
    }

    pub fn load(self: *Player, map: *const Map) void {
        self.tile = clampTile(map, .init(@floor(map.init_tile_focus.x), @floor(map.init_tile_focus.y)));
        self.destination = null;
        self.setSelected(false);
    }

    pub fn draw(self: *const Player, map: *const Map) void {
        if (map.tile_count_x == 0 or map.tile_count_y == 0) return;
        map.drawTileHighlight(self.tile, if (self.selected) rl.Color.yellow else rl.Color.lime);
    }

    pub fn contains(self: *const Player, tile: rl.Vector2) bool {
        return tile.x >= self.tile.x and tile.x < self.tile.x + 1 and
            tile.y >= self.tile.y and tile.y < self.tile.y + 1;
    }

    pub fn setSelected(self: *Player, selected: bool) void {
        self.selected = selected;
        if (!selected) {
            if (self.destination == null) self.step_elapsed = 0;
            self.last_direction = .zero();
        }
    }

    pub fn setMovementMode(self: *Player, mode: MovementMode) void {
        self.movement_mode = mode;
        self.destination = null;
        self.step_elapsed = 0;
        self.last_direction = .zero();
        if (mode == .CardinalTiled) self.tile = .init(@round(self.tile.x), @round(self.tile.y));
    }

    pub fn keyboardDirection(keyboard: *Keyboard) rl.Vector2 {
        if (keyboard.activeKeysInclude(&.{ .LeftControl, .RightControl, .LeftAlt, .RightAlt }, .{})) return .zero();
        var direction = rl.Vector2.zero();
        if (keyboard.activeKeysInclude(&.{ .W, .Up }, .{})) direction.y -= 1;
        if (keyboard.activeKeysInclude(&.{ .S, .Down }, .{})) direction.y += 1;
        if (keyboard.activeKeysInclude(&.{ .A, .Left }, .{})) direction.x -= 1;
        if (keyboard.activeKeysInclude(&.{ .D, .Right }, .{})) direction.x += 1;
        return direction;
    }

    // A destination command is separate from movement so a pathfinder can supply waypoints later.
    pub fn requestMovement(self: *Player, map: *const Map, pointer_tile: rl.Vector2) bool {
        if (!self.selected or !self.update_from_click) return false;
        if (pointer_tile.x < 0 or pointer_tile.y < 0 or
            pointer_tile.x >= @as(f32, @floatFromInt(map.tile_count_x)) or
            pointer_tile.y >= @as(f32, @floatFromInt(map.tile_count_y))) return false;
        const target = if (self.movement_mode == .CardinalTiled)
            rl.Vector2.init(@floor(pointer_tile.x), @floor(pointer_tile.y))
        else
            pointer_tile.subtract(.init(0.5, 0.5));
        self.destination = clampTile(map, target);
        self.step_elapsed = 0;
        self.last_direction = .zero();
        return true;
    }

    pub fn update(self: *Player, map: *const Map, input: Input, delta_time: f32) void {
        std.debug.assert(std.math.isFinite(delta_time) and delta_time >= 0);
        std.debug.assert(std.math.isFinite(self.speed) and self.speed > 0);
        if (!input.active or map.tile_count_x == 0 or map.tile_count_y == 0) return;
        self.tile = clampTile(map, self.tile);
        if (input.select and !input.mouse_blocked) {
            self.setSelected(if (input.pointer_tile) |tile| self.contains(tile) else false);
        }
        if (self.selected and input.move and !input.mouse_blocked) {
            if (input.pointer_tile) |tile| _ = self.requestMovement(map, tile);
        }
        var direction = if (self.selected and self.update_from_keyboard) input.direction else rl.Vector2.zero();
        if (self.movement_mode != .EightDirectionalFree and direction.x != 0) direction.y = 0;
        if (direction.x != 0 or direction.y != 0) {
            self.destination = null;
            direction = direction.normalize();
            if (self.movement_mode == .CardinalTiled) {
                if (direction.x != self.last_direction.x or direction.y != self.last_direction.y) {
                    self.step_elapsed = 0;
                    self.tile = clampTile(map, self.tile.add(direction));
                } else {
                    self.tile = clampTile(map, self.tile.add(direction.scale(self.tileSteps(delta_time))));
                }
            } else self.tile = clampTile(map, self.tile.add(direction.scale(self.speed * delta_time)));
            self.last_direction = direction;
        } else {
            self.last_direction = .zero();
            if (self.destination != null) {
                const distance = if (self.movement_mode == .CardinalTiled) self.tileSteps(delta_time) else self.speed * delta_time;
                self.moveTowardDestination(distance);
            } else self.step_elapsed = 0;
        }
    }

    fn tileSteps(self: *Player, delta_time: f32) f32 {
        self.step_elapsed += delta_time;
        const steps = @floor(self.step_elapsed * self.speed);
        self.step_elapsed = @max(0, self.step_elapsed - steps / self.speed);
        return steps;
    }

    fn moveTowardDestination(self: *Player, distance: f32) void {
        const target = self.destination orelse return;
        var remaining = distance;
        while (remaining > 0) {
            const delta = target.subtract(self.tile);
            if (delta.x == 0 and delta.y == 0) break;
            var waypoint = target;
            if (self.movement_mode == .EightDirectionalFree and delta.x != 0 and delta.y != 0) {
                const diagonal = @min(@abs(delta.x), @abs(delta.y));
                waypoint = self.tile.add(.init(std.math.sign(delta.x) * diagonal, std.math.sign(delta.y) * diagonal));
                if (@abs(delta.x) <= @abs(delta.y)) waypoint.x = target.x else waypoint.y = target.y;
            } else if (delta.x != 0) waypoint.y = self.tile.y;
            const segment = waypoint.subtract(self.tile);
            const length = segment.length();
            if (length > remaining) {
                self.tile = self.tile.add(segment.scale(remaining / length));
                break;
            }
            self.tile = waypoint;
            remaining -= length;
        }
        if (self.tile.x == target.x and self.tile.y == target.y) {
            self.destination = null;
            self.step_elapsed = 0;
        }
    }

    fn clampTile(map: *const Map, tile: rl.Vector2) rl.Vector2 {
        const max_x = @as(f32, @floatFromInt(map.tile_count_x -| 1));
        const max_y = @as(f32, @floatFromInt(map.tile_count_y -| 1));
        return .init(std.math.clamp(tile.x, 0, max_x), std.math.clamp(tile.y, 0, max_y));
    }
};
