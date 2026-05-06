const std = @import("std");
const Io = std.Io;

const ANSI_COLORS = [_][]const u8{
    "\x1b[1;31m",
    "\x1b[1;32m",
    "\x1b[1;33m",
    "\x1b[1;34m",
    "\x1b[1;35m",
    "\x1b[1;36m",
};

const Mark = struct {
    idx: usize,
    len: usize,
    color_seq: []const u8,
};

fn find(haystack: []const u8, needle: []const [:0]const u8) ?Mark {
    var idx: ?Mark = null;
    for (needle, 0..) |target, t_idx| {
        const assigned_color = ANSI_COLORS[t_idx % ANSI_COLORS.len];
        if (std.mem.indexOf(u8, haystack, target)) |i| {
            idx = if (idx) |id| (if (i < id.idx) .{ .idx = i, .len = target.len, .color_seq = assigned_color } else id) else .{ .idx = i, .len = target.len, .color_seq = assigned_color };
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
            try writer.print("{s}{s}\x1b[m", .{ mark.color_seq, buf[abs_index .. abs_index + mark.len] });
            i = abs_index + mark.len;
        }

        if (i < b_read)
            try writer.print("{s}", .{buf[i..b_read]});

        if (eof) break;
    }
}
