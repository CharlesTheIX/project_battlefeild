const std = @import("std");
const rl = @import("raylib");
const DiceType = @import("lib/dice_type.zig").DiceType;

pub const Dice = struct {
    results: []u8 = &.{},
    allocator: std.mem.Allocator,

    pub fn deinit(self: *Dice) void {
        if (self.results.len > 0) self.allocator.free(self.results);
        self.results = &.{};
    }

    pub fn init(allocator: std.mem.Allocator) Dice {
        return .{ .allocator = allocator };
    }

    pub fn roll(self: *Dice, dice_type: DiceType, count: usize) void {
        if (self.results.len > 0) self.allocator.free(self.results);
        var results: []u8 = &.{};
        if (count > 0) {
            results = self.allocator.alloc(u8, count) catch {
                if (results.len > 0) self.allocator.free(results);
                std.debug.print("Failed to allocate memory for dice roll\n", .{});
                return;
            };
            for (results) |*result| result.* = @intCast(rl.getRandomValue(1, @intCast(dice_type.sides())));
        }
        self.results = results;
    }
};
