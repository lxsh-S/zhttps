const std = @import("std");
const requests = @import("requests.zig");
const routes = @import("routes.zig");

pub fn serve_connection(io: std.Io, gpa: std.mem.Allocator, stream: std.Io.net.Stream) void {
    defer stream.close(io);

    var in_buffer: [8192]u8 = undefined;
    var out_buffer: [8192]u8 = undefined;

    var conn_reader = stream.reader(io, &in_buffer);
    var conn_writer = stream.writer(io, &out_buffer);
    var http = std.http.Server.init(&conn_reader.interface, &conn_writer.interface);

    var arena_state: std.heap.ArenaAllocator = .init(gpa);
    defer arena_state.deinit();

    // single connection can carry multiple requests
    while (http.reader.state == .ready) {
        _ = arena_state.reset(.retain_capacity);
        var request = http.receiveHead() catch |err| switch (err) {
            error.HttpConnectionClosing => return,
            else => {
                std.debug.print("bad request: {t}\n", .{err});
                return;
            },
        };
        requests.serve_request(arena_state.allocator(), &request) catch |err| {
            std.debug.print("error while answering: {t}\n", .{err});
            return;
        };
    }
}
