const std = @import("std");

pub fn server_connection(io: std.Io, gpa: std.mem.Allocator, stream: std.Io.net.Stream) void {
    defer stream.close(io);

    var in_buffer
}
