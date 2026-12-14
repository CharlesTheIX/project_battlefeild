const rl = @import("raylib");
const MainHub = @import("root.zig").MainHub;
const MainHubContent = @import("lib/main_hub_content.zig").MainHubContent;
const BuildingsButton = @import("lib/buildings_button.zig").BuildingsButton;

pub fn getBuildingsButtonRec(main_hub_ptr: *MainHub, offset_ptr: *rl.Vector2) rl.Rectangle {
    const expanded = main_hub_ptr.*.expanded;
    const sidebar_rec = main_hub_ptr.*.sidebar_rec;
    var rec = rl.Rectangle.init(sidebar_rec.x + offset_ptr.*.x, sidebar_rec.y + offset_ptr.*.y, 32, 32);
    if (expanded) rec.width = sidebar_rec.width - main_hub_ptr.*.pad * 2;
    return rec;
}

pub fn getBuildingsMenuOptionRec(background_rec: rl.Rectangle, pad: u8, close_rec: rl.Rectangle, index: usize) rl.Rectangle {
    const pad_f32: f32 = @floatFromInt(pad);
    const y = background_rec.y + pad_f32 * 2 + 48 + @as(f32, @floatFromInt(index)) * (32 + pad_f32);
    const height = @min(32, @max(0, close_rec.y - pad_f32 - y));
    return .init(background_rec.x + pad_f32, y, @max(0, background_rec.width - pad_f32 * 2), height);
}

pub fn getMainHubContentCloseRec(main_hub_content_ptr: *MainHubContent, pad: u8) rl.Rectangle {
    const pad_f32: f32 = @floatFromInt(pad);
    const width = @max(0, main_hub_content_ptr.*.background_rec.width - pad_f32 * 2);
    const height = @min(32, @max(0, main_hub_content_ptr.*.background_rec.height - pad_f32 * 2));
    return .init(main_hub_content_ptr.*.background_rec.x + pad_f32, main_hub_content_ptr.*.background_rec.y + main_hub_content_ptr.*.background_rec.height - pad_f32 - height, width, height);
}
