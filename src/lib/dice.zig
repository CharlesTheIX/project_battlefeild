const std = @import("std");
const rl = @import("raylib");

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

pub const DiceType = enum {
    D4,
    D6,
    D12,
    D20,

    pub fn sides(self: DiceType) u8 {
        return switch (self) {
            .D4 => 4,
            .D6 => 6,
            .D12 => 12,
            .D20 => 20,
        };
    }

    pub fn toSlice(self: DiceType) []const u8 {
        return switch (self) {
            .D4 => "D4",
            .D6 => "D6",
            .D12 => "D12",
            .D20 => "D20",
        };
    }
};
