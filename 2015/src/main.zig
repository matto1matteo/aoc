const std = @import("std");
const Io = std.Io;

const _2015 = @import("_2015");
const Problem = _2015.Problem;

pub fn main(init: std.process.Init) !void {
    const allocator = std.heap.page_allocator;
    var day02 = _2015.Day02 {.io = init.io};
    var day03 = _2015.Day03 {.io = init.io};
    var day04 = _2015.Day04 {.io = init.io};
    var problems: [25]?Problem = @splat(null);
    problems[1] = day02.interface();
    problems[2] = day03.interface();
    problems[3] = day04.interface();
    const delimiter: [100]u8 = @splat('-');

    for (problems, 0..) |problem, i| {
        if (problem == null) continue;
        std.debug.print("{s}\n", .{delimiter});
        std.debug.print("Day {d}:\n", .{i + 1});
        const solution = try problem.?.firstSolution(allocator);
        defer allocator.free(solution);
        std.debug.print("{s}\n", .{solution});
        const secondSolution = try problem.?.secondSolution(allocator);
        defer allocator.free(secondSolution);
        std.debug.print("{s}\n", .{secondSolution});
        std.debug.print("{s}\n", .{delimiter});
    }
}

test "Ref all tests" {
    std.testing.refAllDecls(@This());
}

