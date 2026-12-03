const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    if (args.len != 2) {
        std.debug.print("Must provide one argument <input-file>\n", .{});

        return error.InvalidArguments;
    }

    // Read the file from the arg
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, args[1], init.gpa, .limited(1024 * 1024));
    defer init.gpa.free(input);

    // Trim trailing newlines, then slice original input to get mutable slice
    const trimmed_len = std.mem.trimEnd(u8, input, "\n").len;
    const trimmed_input = input[0..trimmed_len];

    std.debug.print("\nOriginal input: {s}\n", .{trimmed_input});

    const part1_result = part1(trimmed_input);
    const part2_result = part2(trimmed_input);

    var buffer: [256]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(init.io, &buffer);
    try stdout.interface.print("Part 1: {d}, Part 2: {d}\n", .{
        part1_result,
        part2_result,
    });
    try stdout.interface.flush();
}

fn part1(input: []const u8) u32 {
    var current_location: u32 = 0;
    var distance_travelled: u32 = 0;

    // Repeated waypoints for map
    const waypoints = [_]u8{ 'r', 'o', 'y', 'g', 'b', 'v' };

    std.debug.print("\nWaypoint pattern: {s}\n", .{waypoints});

    for (input) |instruction| {
        // If next instruction is same as current location on map it's a full 6 step move
        if (waypoints[current_location] == instruction) {
            distance_travelled += 6;
            continue;
        }

        while (waypoints[current_location] != instruction) {
            current_location += 1;
            if (current_location == 6) {
                // loop back around to start of waypoint pattern
                current_location = 0;
            }
            distance_travelled += 1;
        }
    }

    return distance_travelled;
}

fn part2(input: []u8) u32 {
    // Max distance for waypoint map is rvbgyo
    const sorted_waypoints = [_]u8{ 'r', 'v', 'b', 'g', 'y', 'o' };

    std.debug.print("\nSorted waypoint pattern: {s}\n", .{sorted_waypoints});

    var remaining = input;

    // Sort input based on sorted waypoints (rvbgyo)
    for (sorted_waypoints) |waypoint| {
        for (remaining) |*next| {
            if (next.* != waypoint) continue;

            const dest = &remaining[0];
            if (dest != next) {
                std.mem.swap(u8, dest, next);
            }

            remaining = remaining[1..];
        }
    }

    std.debug.print("\nInput after sort: {s}\n", .{input});

    return part1(input);
}
