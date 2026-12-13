const std = @import("std");
const rl = @import("raylib");
const KeyboardKey = @import("keyboard_key.zig").KeyboardKey;

pub const Keyboard = struct {
    next_key_id: u64 = 0,
    active_keys: std.AutoHashMap(KeyboardKey, u64),

    pub fn deinit(self: *Keyboard) void {
        self.next_key_id = 0;
        self.active_keys.deinit();
    }

    pub fn init(allocator: std.mem.Allocator) Keyboard {
        return Keyboard{
            .active_keys = std.AutoHashMap(KeyboardKey, u64).init(allocator),
        };
    }

    pub fn update(self: *Keyboard) void {
        var pressed_key = rl.getKeyPressed();
        while (pressed_key != .null) : (pressed_key = rl.getKeyPressed()) {
            const key = KeyboardKey.fromRl(pressed_key) orelse continue;
            if (self.active_keys.get(key) != null) continue;
            self.next_key_id += 1;
            _ = self.active_keys.put(key, self.next_key_id) catch {};
        }

        for (KeyboardKey.arr()) |key| {
            const is_down = rl.isKeyDown(key.toRl());
            if (is_down) {
                if (self.active_keys.get(key) == null) {
                    self.next_key_id += 1;
                    _ = self.active_keys.put(key, self.next_key_id) catch {};
                }
            } else _ = self.active_keys.remove(key);
        }
    }
};
