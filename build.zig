const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    b.dependOnDirectoryContents(b.path("src"));
    const io = b.graph.io;
    const dir = b.root.openDir(io, "src", .{ .iterate = true }) catch |err|
        std.debug.panic("could not open src/: {s}", .{@errorName(err)});
    defer dir.close(io);

    var entries = dir.iterate();
    while (entries.next(io) catch |err|
        std.debug.panic("could not read src/: {s}", .{@errorName(err)})) |entry|
    {
        if (entry.kind != .file or !isDayFile(entry.name)) continue;
        const exe = b.addExecutable(.{
            .name = b.graph.dupeString(entry.name[0..5]),
            .root_module = b.createModule(.{
                .root_source_file = b.path(b.fmt("src/{s}", .{entry.name})),
                .target = target,
                .optimize = optimize,
            }),
        });
        b.installArtifact(exe);
    }
}

fn isDayFile(name: []const u8) bool {
    return name.len == 9 and
        std.mem.startsWith(u8, name, "day") and
        std.ascii.isDigit(name[3]) and
        std.ascii.isDigit(name[4]) and
        std.mem.endsWith(u8, name, ".zig");
}
