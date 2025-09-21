const std = @import("std");
const opentui = @import("opentui");
const gp = opentui.grapheme;

pub fn main() !void {
    const allocator = std.heap.page_allocator;

    const pool = gp.initGlobalPool(allocator);
    defer gp.deinitGlobalPool();

    const unicode_data = gp.initGlobalUnicodeData(allocator);
    defer gp.deinitGlobalUnicodeData(allocator);

    const graphemes_ptr, const display_width_ptr = unicode_data;

    var renderer = try opentui.CliRenderer.create(
        allocator,
        80,
        24,
        pool,
        graphemes_ptr,
        display_width_ptr,
        false,
    );
    defer renderer.destroy();

    const background = opentui.RGBA{ 0.07, 0.07, 0.07, 1.0 };
    const accent = opentui.RGBA{ 1.0, 0.85, 0.3, 1.0 };
    const text = opentui.RGBA{ 0.85, 0.85, 0.85, 1.0 };

    renderer.setBackgroundColor(background);
    renderer.setupTerminal(true);

    const spinner_frames = [_][]const u8{ "|", "/", "-", "\\" };
    var next_buffer = renderer.getNextBuffer();

    var frame: usize = 0;
    while (frame < 100) : (frame += 1) {
        try next_buffer.clear(background, null);
        try next_buffer.drawText("OpenTUI - Zig demo", 2, 1, accent, null, 0);
        try next_buffer.drawText("Rendering directly from Zig.", 2, 3, text, null, 0);

        const spinner = spinner_frames[frame % spinner_frames.len];
        try next_buffer.drawText(spinner, 2, 5, accent, null, 0);

        var frame_text_buf: [32]u8 = undefined;
        const frame_text = try std.fmt.bufPrint(&frame_text_buf, "Frame {d}", .{frame});
        try next_buffer.drawText(frame_text, 6, 5, text, null, 0);

        renderer.render(frame == 0);
        std.time.sleep(80 * std.time.ns_per_ms);
    }

    try next_buffer.clear(background, null);
    try next_buffer.drawText("Done! Press Enter to exit.", 2, 3, text, null, 0);
    renderer.render(true);

    var stdin = std.io.getStdIn().reader();
    _ = stdin.readByte() catch {};
}
