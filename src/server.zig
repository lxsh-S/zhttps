const std = @import("std");
const print = std.debug.print;

const routes = @import("routes.zig");
const connection = @import("connection.zig");

pub fn run_server(init: std.process.Init) !void {
    const io = init.io;

    var group: std.Io.Group = .init;
    defer group.cancel(io);

    // const arena = init.arena.allocator();
    //
    // const Try = struct { std.http.Method, []const u8, []const u8 };
    //
    // const tries = [_]Try{
    //     .{ .GET, "/", "" },
    //     .{ .GET, "/hello?name=laksh%20LoveZig\n", "" },
    //     .{ .GET, "/hello", "" },
    //     .{ .POST, "/echo", "Zig is fun for most!\n" },
    //     .{ .GET, "/echo", "" },
    //     .{ .GET, "/nope", "" },
    // };
    //
    // for (tries) |t| {
    //     const method, const target, const body = t;
    //     const response = try routes.route(arena, method, target, body);
    //
    //     print("{t} {s} -> {d} {s}", .{ method, target, @backingInt(response.status), response.body });
    // }

    const address = try std.Io.net.IpAddress.parse("127.0.0.1", 8000);
    var server = try address.listen(io, .{ .reuse_address = true });
    defer server.deinit(io);

    print("listening to http://127.0.0.1:8000\n", .{});

    while (true) {
        const stream = try server.accept(io);

        group.concurrent(io, connection.serve_connection, .{ io, init.gpa, stream }) catch {
            connection.serve_connection(io, init.gpa, stream);
        };
    }
}
