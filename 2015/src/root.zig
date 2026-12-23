//! By convention, root.zig is the root source file when making a package.
const std = @import("std");
const Io = std.Io;
pub const Problem = @import("problem.zig");
pub const Day02 = @import("day02.zig");
pub const Day03 = @import("day03.zig");
pub const Day04 = @import("day04.zig");

test "Ref all tests" {
    std.testing.refAllDecls(@This());
}
