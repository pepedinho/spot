const std = @import("std");
const Io = std.Io;

const Mark = struct {
    idx: usize,
    len: usize,
};

fn find(haystack: []const u8, needle: []const [:0]const u8) ?Mark {
    var idx: ?Mark = null;
    for (needle) |target| {
        if (std.mem.indexOf(u8, haystack, target)) |i| {
            idx = if (idx) |id| (if (i < id.idx) .{ .idx = i, .len = target.len } else id) else .{ .idx = i, .len = target.len };
        }
    }
    return idx;
}

pub fn colorize(reader: *Io.Reader, writer: *Io.Writer, target: []const [:0]const u8) !void {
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
        while (find(buf[i..b_read], target)) |mark| {
            const relative_index = mark.idx;
            const abs_index = i + relative_index;
            try writer.print("{s}", .{buf[i..abs_index]});
            try writer.print("\x1b[1;31m{s}\x1b[m", .{buf[abs_index .. abs_index + mark.len]});
            i = abs_index + mark.len;
        }
        std.log.info("i == {d}", .{i});
        if (i == 0) {
            try writer.print("{s}", .{buf});
        } else try writer.print("{s}", .{buf[i..b_read]});

        std.log.info("currend end: {d}", .{b_read});

        if (eof) break;
    }
}
