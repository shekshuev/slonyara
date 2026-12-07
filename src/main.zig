const std = @import("std");

const core = @import("core");
const native_sdk = @import("native_sdk");
const runner = @import("runner");

const controller = @import("app/controller.zig");
const config = @import("config.zig");
const windows = @import("ui/windows/windows.zig");

pub const Model = controller.Model;
pub const Msg = controller.Msg;
const Config = config.Config;

pub const panic = std.debug.FullPanic(native_sdk.debug.capturePanic);

pub fn main(init: std.process.Init) !void {
    const cfg = try Config.load(init.minimal.args, init.environ_map);
    switch (cfg.mode) {
        .gui => try runGui(init),
        .tui => runTui(),
    }
}

fn runGui(init: std.process.Init) !void {
    const app = try controller.create(std.heap.page_allocator, init.io);
    defer app.destroy();

    try runner.runWithOptions(controller.application(app), .{
        .app_name = "slonyara",
        .window_title = "Slonyara",
        .bundle_id = "dev.shekshuev.slonyara",
        .icon_path = "assets/icon.png",
        .default_frame = native_sdk.geometry.RectF.init(
            0,
            0,
            windows.intro.width,
            windows.intro.height,
        ),
        .js_window_api = false,
        .security = .{
            .permissions = &.{
                native_sdk.security.permission_command,
                native_sdk.security.permission_view,
            },
            .navigation = .{
                .allowed_origins = &.{ "zero://inline", "zero://app" },
            },
        },
    }, init);
}

fn runTui() void {
    std.debug.print("Not implemented yet", .{});
}

test {
    _ = core;
    _ = windows;
    _ = config;
}
