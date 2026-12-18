const std = @import("std");
const Problem = @This();

pub const VTable = struct {
    firstSolution: *const fn (self: *anyopaque, allocator: std.mem.Allocator) anyerror![]u8,
    secondSolution: *const fn (self: *anyopaque, allocator: std.mem.Allocator) anyerror![]u8,
};

context: *anyopaque,
vtable: *const VTable,

pub fn firstSolution(self: Problem, allocator: std.mem.Allocator) ![]u8 {
    return self.vtable.firstSolution(self.context, allocator);
}

pub fn secondSolution(self: Problem, allocator: std.mem.Allocator) ![]u8 {
    return self.vtable.secondSolution(self.context, allocator);
}
