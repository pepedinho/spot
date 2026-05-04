//! By convention, root.zig is the root source file when making a package.
const std = @import("std");
const Io = std.Io;

/// This is a documentation comment to explain the `printAnotherMessage` function below.
///
/// Accepting an `Io.Writer` instance is a handy way to write reusable code.
pub fn printAnotherMessage(writer: *Io.Writer) Io.Writer.Error!void {
    try writer.print("Run `zig build test` to run the tests.\n", .{});
}

pub fn add(a: i32, b: i32) i32 {
    return a + b;
}

test "basic add functionality" {
    try std.testing.expect(add(3, 7) == 10);
}

pub fn colorize(reader: *Io.Reader, writer: *Io.Writer, target: []const u8) !void {
    var buf: [4096]u8 = undefined;

    while (true) {
        reader.readSliceAll(&buf) catch |err| {
            if (err == error.EndOfStream) break;
            std.log.err("err: {s}", .{@errorName(err)});
        };
        try writer.print("buf: {s}", .{buf});
        const s = std.mem.indexOf(u8, &buf, target);
        if (s) |index| {
            try writer.print("{s}", .{buf[0..index]});
            try writer.print("\x1b[1;31m{s}\x1b[m", .{buf[index .. index + target.len]});
            try writer.print("{s}", .{buf[index + target.len ..]});
        }
    }
}
