const std = @import("std");
const Self = @This();
const Problem = @import("./problem.zig");
const basePath = @import("OPTIONS").RESOURCES;

inputFile: []const u8 = "03.txt",
io: std.Io,

const Position = struct {
    x: i32,
    y: i32,

    fn add(self: *const Position, other: *const Position) Position {
        return Position{
            .x = self.x + other.x,
            .y = self.y + other.y,
        };
    }
};


fn firstSolution(self: *anyopaque, allocator: std.mem.Allocator) ![]u8 {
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

    var map = std.AutoHashMap(Position, bool).init(allocator);
    defer map.deinit();
    var currentPos = Position{ .x = 0, .y = 0 };
    _ = try map.put(currentPos, true);

    while (reader.peekByte()) |c| {
        switch (c) {
            '>' => {
                const pos = Position{ .x = 1, .y = 0 };
                currentPos = currentPos.add(&pos);
                _ = try map.put(currentPos, true);
            },
            '<' => {
                const pos = Position{ .x = -1, .y = 0 };
                currentPos = currentPos.add(&pos);
                _ = try map.put(currentPos, true);
            },
            '^' => {
                const pos = Position{ .x = 0, .y = 1 };
                currentPos = currentPos.add(&pos);
                _ = try map.put(currentPos, true);
            },
            'v' => {
                const pos = Position{ .x = 0, .y = -1 };
                currentPos = currentPos.add(&pos);
                _ = try map.put(currentPos, true);
            },
            ' ', '\n' => {
                // Ignore whitespace
            },
            else => {
                return error.InvalidInput;
            }
        }
        reader.toss(1);
    } else |err| {
        if (err != error.EndOfStream) {
            return err;
        }
    }
    return allocator.print("First solution: {d}", .{map.count()});
}

fn secondSolution(self: *anyopaque, allocator: std.mem.Allocator) ![]u8 {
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

    var map = std.AutoHashMap(Position, bool).init(allocator);
    defer map.deinit();
    var currentPos = Position{ .x = 0, .y = 0 };
    var currentPosRobo = Position{ .x = 0, .y = 0 };
    _ = try map.put(currentPos, true);

    while (reader.peek(2)) |c| {
        if (c.len != 2) {
            return error.InvalidInput;
        }
        const santa = c[0];
        const roboSanta = c[1];
        currentPos = try returnNewPosition(currentPos, santa);
        currentPosRobo = try returnNewPosition(currentPosRobo, roboSanta);
        try map.put(currentPos, true);
        try map.put(currentPosRobo, true);
        reader.toss(2);
    } else |err| {
        if (err != error.EndOfStream) {
            return err;
        }
    }
    return allocator.print("First solution: {d}", .{map.count()});
}

fn returnNewPosition(currentPos: Position, indication: u8) !Position {
    switch (indication) {
        '>' => {
            const pos = Position{ .x = 1, .y = 0 };
            return currentPos.add(&pos);
        },
        '<' => {
            const pos = Position{ .x = -1, .y = 0 };
            return currentPos.add(&pos);
        },
        '^' => {
            const pos = Position{ .x = 0, .y = 1 };
            return currentPos.add(&pos);
        },
        'v' => {
            const pos = Position{ .x = 0, .y = -1 };
            return currentPos.add(&pos);
        },
        ' ', '\n' => {
            // Ignore whitespace
        },
        else => {
            return error.InvalidInput;
        }
    }

    return currentPos;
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
