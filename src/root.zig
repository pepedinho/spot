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
    var buf: [4096]u8 = .{0} ** 4096;

    var eof = false;
    while (true) {
        const b_read = reader.readSliceShort(&buf) catch |err| {
            if (err == error.EndOfStream) {
                eof = !eof;
                break;
            } else {
                break;
            }
        };

        if (b_read == 0) break;
        var i: usize = 0;
        while (std.mem.indexOf(u8, buf[i..b_read], target)) |relative_index| {
            const abs_index = i + relative_index;
            try writer.print("{s}", .{buf[i..abs_index]});
            try writer.print("\x1b[1;31m{s}\x1b[m", .{buf[abs_index .. abs_index + target.len]});
            i = abs_index + target.len;
        }
        std.log.info("i == {d}", .{i});
        if (i == 0) {
            try writer.print("{s}", .{buf});
        } else try writer.print("{s}", .{buf[i..b_read]});

        std.log.info("currend end: {d}", .{b_read});

        if (eof) break;
    }
}
