const std = @import("std");

const Inventory = struct { value: u32, count: usize };

pub fn main(init: std.process.Init) !void {
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    if (args.len != 2) {
        std.debug.print("Must provide one argument <input-file>\n", .{});

        return error.InvalidArguments;
    }

    // Read the file from the arg
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, args[1], init.gpa, .limited(1024 * 1024));
    defer init.gpa.free(input);

    // Create tokenized iterator for each line of the file
    var tokens = std.mem.tokenizeAny(u8, input, "\n");

    // Create hashmap for counts of each token
    var counts = std.AutoHashMap(u32, usize).init(init.gpa);
    defer counts.deinit();

    // Tally up the counts
    while (tokens.next()) |token| {
        const value = try std.fmt.parseInt(u32, token, 10);
        const entry = try counts.getOrPut(value);

        if (!entry.found_existing) {
            entry.value_ptr.* = 0;
        }
        entry.value_ptr.* += 1;
    }

    var top: [3]Inventory = @splat(.{ .value = 0, .count = 0 });

    const empty_count = std.math.maxInt(usize);
    var bot: [3]Inventory = @splat(.{ .value = 0, .count = empty_count });

    var it = counts.iterator();

    while (it.next()) |entry| {
        const original: Inventory = .{ .value = entry.key_ptr.*, .count = entry.value_ptr.* };
        var top_candidate = original;

        // If candidate has greater count then any currently in top, swap candidate with that slot, then continue evaluating rest of top against new candidate
        for (&top) |*slot| {
            if (top_candidate.count > slot.count) {
                std.mem.swap(Inventory, slot, &top_candidate);
            }
        }

        var bot_candidate = original;
        // If candidate has smaller count then any currently in top, swap candidate with that slot, then continue evaluating rest of top against new candidate
        for (&bot) |*slot| {
            if (bot_candidate.count < slot.count) {
                std.mem.swap(Inventory, slot, &bot_candidate);
            }
        }
    }

    for (top) |entry| {
        std.debug.print("{d}: {d} times\n", .{ entry.value, entry.count });
    }

    for (bot) |entry| {
        std.debug.print("{d}: {d} times\n", .{ entry.value, entry.count });
    }

    const part1_result: u32 = top[0].value * top[1].value * top[2].value;
    const part2_result: u32 = bot[0].value * bot[1].value * bot[2].value;

    var buffer: [256]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(init.io, &buffer);

    try stdout.interface.print("Part 1: {d}\nPart 2: {d}\n", .{
        part1_result,
        part2_result,
    });
    try stdout.interface.flush();
}
