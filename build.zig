const std = @import("std");

pub fn build(b: *std.Build) void {
    const optimize = b.standardOptimizeOption(.{});
    const target = b.standardTargetOptions(.{});
    const raylib_dep = b.dependency("raylib_zig", .{ .target = target, .optimize = optimize });

    const raylib_mod = raylib_dep.module("raylib");
    const embedded_assets_mod = b.createModule(.{ .target = target, .root_source_file = b.path("embedded_files.zig") });
    const app_mod = b.addModule("project_battlefield", .{
        .target = target,
        .root_source_file = b.path("src/root.zig"),
        .imports = &.{
            .{ .name = "raylib", .module = raylib_mod },
            .{ .name = "embedded_assets", .module = embedded_assets_mod },
        },
    });

    const exe = b.addExecutable(.{
        .name = "project_battlefield",
        .root_module = b.createModule(.{
            .optimize = optimize,
            .target = target,
            .root_source_file = b.path("src/main.zig"),
            .imports = &.{
                .{ .name = "raylib", .module = raylib_mod },
                .{ .name = "project_battlefield", .module = app_mod },
            },
        }),
    });

    const raylib_artifact = raylib_dep.artifact("raylib");
    exe.root_module.linkLibrary(raylib_artifact);
    b.installArtifact(exe);

    const run_step = b.step("run", "Run the app");
    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);
    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();
}
