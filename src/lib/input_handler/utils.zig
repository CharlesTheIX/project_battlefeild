const rl = @import("raylib");
const Mouse = @import("lib/mouse.zig").Mouse;
const Keyboard = @import("lib/keyboard.zig").Keyboard;
const MouseClick = @import("lib/mouse_click.zig").MouseClick;
const KeyboardKey = @import("lib/keyboard_key.zig").KeyboardKey;

pub fn getKeyboardActiveKeysInclude(keyboard_ptr: *Keyboard, keys: []const KeyboardKey, opts: struct { filter: enum { And, Or } = .Or }) bool {
    switch (opts.filter) {
        .And => {
            for (keys) |key| {
                if (keyboard_ptr.*.active_keys.get(key) == null) return false;
            }
            return true;
        },
        .Or => {
            for (keys) |key| {
                if (keyboard_ptr.*.active_keys.get(key) != null) return true;
            }
            return false;
        },
    }
}

pub fn getKeyboardMostRecentlyPressedKey(keyboard_ptr: *Keyboard) ?KeyboardKey {
    var most_recent_time: u64 = 0;
    var most_recent_key: ?KeyboardKey = null;
    var active_keys_it = keyboard_ptr.*.active_keys.iterator();
    while (active_keys_it.next()) |entry| {
        if (entry.value_ptr.* > most_recent_time) {
            most_recent_key = entry.key_ptr.*;
            most_recent_time = entry.value_ptr.*;
        }
    }
    return most_recent_key;
}

pub fn getMouseActiveClicksInclude(mouse_ptr: *Mouse, clicks: []const MouseClick, opts: struct { filter: enum { And, Or } = .Or }) bool {
    switch (opts.filter) {
        .And => {
            for (clicks) |click| {
                if (mouse_ptr.*.active_clicks.get(click) == null) return false;
            }
            return true;
        },
        .Or => {
            for (clicks) |click| {
                if (mouse_ptr.*.active_clicks.get(click) != null) return true;
            }
            return false;
        },
    }
}

pub fn getMouseMostRecentClick(mouse_ptr: *Mouse) ?MouseClick {
    var most_recent_time: u64 = 0;
    var most_recent_click: ?MouseClick = null;
    var active_clicks_it = mouse_ptr.*.active_clicks.iterator();
    while (active_clicks_it.next()) |entry| {
        if (entry.value_ptr.* > most_recent_time) {
            most_recent_click = entry.key_ptr.*;
            most_recent_time = entry.value_ptr.*;
        }
    }
    return most_recent_click;
}

pub fn getMouseWorldPos(mouse_ptr: *Mouse, rl_camera_ptr: *rl.Camera2D) rl.Vector2 {
    return rl.getScreenToWorld2D(mouse_ptr.*.pos, rl_camera_ptr.*);
}
