const std = @import("std");
const Self = @This();
const Problem = @import("problem.zig");
const md5 = std.crypto.hash.Md5;
const String = std.ArrayList(u8);
const basePath = @import("OPTIONS").RESOURCES;


inputFile: []const u8 = "04.txt",
io: std.Io,

fn firstSolution(self: *anyopaque, allocator: std.mem.Allocator) ![]u8 {
    const p: *Self = @ptrCast(@alignCast(self));
    const cwd = std.Io.Dir.cwd();

    const paths = &[_][]const u8{@import("OPTIONS").RESOURCES, p.inputFile};
    const relativePath = try std.fs.path.resolveAlloc(allocator, paths);
    defer allocator.free(relativePath);
    const path = try cwd.realPathFileAlloc(p.io, relativePath, allocator);

    const file = try std.Io.Dir.openFileAbsolute(p.io, path, .{});
    defer file.close(p.io);
    var buff: [512]u8 = undefined;
    var fileReader = file.reader(p.io, &buff);
    var reader: *std.Io.Reader = &fileReader.interface;

    const key = try reader.take(8);

    var s = try String.initCapacity(allocator, 8);
    defer s.deinit(allocator);
    try s.appendSlice(allocator, key);

    var o: u64 = 0;
    var md5Buff: [16]u8 = undefined;
    md5.hash(s.items, &md5Buff, .{});
    var md5Hex = std.fmt.bytesToHex(&md5Buff, .upper);


    while (true) {
        if (std.mem.startsWith(u8, &md5Hex, "00000")) {
            break;
        }

        s.clearAndFree(allocator);
        try s.appendSlice(allocator, key);
        const n = try  allocator.print("{d}", .{o});
        try s.appendSlice(allocator, n);
        md5.hash(s.items, &md5Buff, .{});
        md5Hex = std.fmt.bytesToHex(&md5Buff, .upper);

        std.debug.print("Iteration: {d}\n", .{o});
        std.debug.print("Hash: {s}\n", .{md5Hex});
        o += 1;
    }

    const output = try s.toOwnedSlice(allocator);

    return allocator.print("First Solution: {s}", .{output});
}
fn secondSolution(self: *anyopaque, allocator: std.mem.Allocator) ![]u8 {
    _ = self;
    _ = allocator;
    unreachable;
}


pub fn interface(self: *Self) Problem {
    return Problem{
        .context = self,
        .vtable = &Problem.VTable{
            .firstSolution = firstSolution,
            .secondSolution = secondSolution,
        },
    };
}
