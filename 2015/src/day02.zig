const std = @import("std");
const t = std.Io.Threaded;
const basePath = @import("OPTIONS").RESOURCES;
const Problem = @import("./problem.zig");

const Self = @This();

inputFile: []const u8 = "02.txt",
io: std.Io,


const PresentDimensions = struct {
    length: u32,
    width: u32,
    height: u32,

    fn smallestArea(self: *const PresentDimensions) u64 {
        const areas = [_]u64{
            self.length * self.width,
            self.width * self.height,
            self.height * self.length,
        };
        var minArea: u64 = areas[0];
        for (areas) |area| {
            if (area < minArea) {
                minArea = area;
            }
        }
        return minArea;
    }

    fn computeArea(self: *const PresentDimensions) u64 {
        return (self.length * self.width * 2)
            + (self.width * self.height * 2)
            + (self.height * self.length * 2)
            + self.smallestArea();
    }

    fn computeVolume(self: *const PresentDimensions) u64 {
        return self.length * self.width * self.height;
    }

    fn smallestPerimeter(self: *const PresentDimensions) u64 {
        const perimeters = [_]u64{
            2 * (self.length + self.width),
            2 * (self.width + self.height),
            2 * (self.height + self.length),
        };
        var minPerimeter: u64 = perimeters[0];
        for (perimeters) |perimeter| {
            if (perimeter < minPerimeter) {
                minPerimeter = perimeter;
            }
        }
        return minPerimeter;
    }

    fn computeRibbon(self: *const PresentDimensions) u64 {
        return self.smallestPerimeter() + self.computeVolume();
    }
};
    

pub fn firstSolution(self: *anyopaque, allocator: std.mem.Allocator) ![]u8 {
    const p: *Self = @ptrCast(@alignCast(self));
    const cwd = std.Io.Dir.cwd();
    
    // build path to input file
    const paths: []const []const u8 = &[_][]const u8{basePath, p.inputFile};
    const relativePath = try std.fs.path.resolveAlloc(allocator, paths);
    defer allocator.free(relativePath);

    // open the input file
    var threadedIo = std.Io.Threaded.init(allocator, .{});
    const io = threadedIo.io();
    const path = try cwd.realPathFileAlloc(p.io, relativePath, allocator);
    const file = try std.Io.Dir.openFileAbsolute(io, path, .{});
    defer file.close(io);
    var buff: [512]u8 = undefined;
    // Remember to use a mutable fileReader, otherwhise it will segfault
    var fileReader = file.reader(io, &buff);
    var reader: *std.Io.Reader = &fileReader.interface;

    // read each line
    var output: u64 = 0;
    while (reader.takeDelimiter('\n')) |line| {
        if (line == null) break;
        const dim = parseLine(line.?, allocator);
        output += dim.computeArea();
    } else |err| {
        if (err != error.EndOfStream) {
            return err;
        }
    }

    return try allocator.print("First Solution: {d}", .{output});
}

/// Parse a string (line of the input) into a PresentDimensions
/// We expect the line to be in the format "LxWxH" where L, W, and H are integers.
fn parseLine(line: []u8, allocator: std.mem.Allocator) PresentDimensions {
    const xs = findInStr(line, 'x', allocator);
    defer allocator.free(xs);
    return PresentDimensions{
        .length = std.fmt.parseInt(u32, line[0..xs[0]], 10) catch unreachable,
        .width = std.fmt.parseInt(u32, line[xs[0]+1..xs[1]], 10) catch unreachable,
        .height = std.fmt.parseInt(u32, line[xs[1]+1..], 10) catch unreachable,
    };
}

/// Find all occurrences of a character in a string and return their indices
fn findInStr(str: []u8, c: u8, allocator: std.mem.Allocator) []usize {
    var list = std.ArrayList(usize).initCapacity(allocator, 4) catch unreachable;
    for (str, 0..) |ch, i| {
        if (ch == c) {
            list.append(allocator, i) catch unreachable;
        }
    }
    return list.toOwnedSlice(allocator) catch unreachable;
}

pub fn secondSolution(self: *anyopaque, allocator: std.mem.Allocator) ![]u8 {
    const p: *Self = @ptrCast(@alignCast(self));
    const cwd = std.Io.Dir.cwd();
    
    // build path to input file
    const paths: []const []const u8 = &[_][]const u8{basePath, p.inputFile};
    const relativePath = try std.fs.path.resolveAlloc(allocator, paths);
    defer allocator.free(relativePath);

    // open the input file
    var threadedIo = std.Io.Threaded.init(allocator, .{});
    const io = threadedIo.io();
    const path = try cwd.realPathFileAlloc(p.io, relativePath, allocator);
    const file = try std.Io.Dir.openFileAbsolute(io, path, .{});
    defer file.close(io);
    var buff: [512]u8 = undefined;
    // Remember to use a mutable fileReader, otherwhise it will segfault
    var fileReader = file.reader(io, &buff);
    var reader: *std.Io.Reader = &fileReader.interface;

    // read each line
    var output: u64 = 0;
    while (reader.takeDelimiter('\n')) |line| {
        if (line == null) break;
        const dim = parseLine(line.?, allocator);
        output += dim.computeRibbon();
    } else |err| {
        if (err != error.EndOfStream) {
            return err;
        }
    }

    return try allocator.print("Second Solution: {d}", .{output});
}

pub fn interface(self: *Self) Problem {
    const vtable = Problem.VTable{
        .firstSolution = firstSolution,
        .secondSolution = secondSolution,
    };
    return Problem{
        .context = self,
        .vtable = &vtable,
    };
}

test "findInStr" {
    const allocator = std.testing.allocator;
    const str = "2x3x4";
    const xs = findInStr(@constCast(str), 'x', allocator);
    defer allocator.free(xs);
    try std.testing.expect(xs.len == 2);
    try std.testing.expect(xs[0] == 1);
    try std.testing.expect(xs[1] == 3);
}

test "parseLine" {
    const allocator = std.testing.allocator;
    const line = "2x3x4";
    const dims = parseLine(@constCast(line), allocator);
    try std.testing.expect(dims.length == 2);
    try std.testing.expect(dims.width == 3);
    try std.testing.expect(dims.height == 4);
}

test "wrapping paper" {
    const package = PresentDimensions {
        .width = 3,
        .length = 2,
        .height = 4,
    };

    try std.testing.expectEqual(58, package.computeArea());
}

test "ribbon" {
    const package = PresentDimensions {
        .width = 3,
        .length = 2,
        .height = 4,
    };

    try std.testing.expectEqual(34, package.computeRibbon());
}
