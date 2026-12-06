const std = @import("std");
const print = std.debug.print;

const routes = @import("routes.zig");

pub fn run_server(init: std.process.Init) !void {
    const io = init.io;

    var group: std.Io.Group = .init;
    defer group.cancel(io);

    const arena = init.arena.allocator();

    const Try = struct { std.http.Method, []const u8, []const u8 };

    const tries = [_]Try{
        .{ .GET, "/", "" },
        .{ .GET, "/hello?name=laksh%20LoveZig", "" },
        .{ .GET, "/hello", "" },
        .{ .POST, "/echo", "Zig is fun for most!" },
        .{ .GET, "/echo", "" },
        .{ .GET, "/nope", "" },
    };

    for (tries) |t| {
        const method, const target, const body = t;
        const response = try routes.route(arena, method, target, body);

        print("{t} {s} -> {d} {s}", .{ method, target, @backingInt(response.status), response.body });
    }

    const address = try std.Io.net.IpAddress.parse("127.0.0.1", 8000);
    var server = try address.listen(io, .{ .reuse_address = true });
    defer server.deinit(io);

    print("listening to http://127.0.0.1:8000", .{});

    while (true) {
        const stream = try server.accept(io);

        group.concurrent(io, serve_connection, .{ io, init.gpa, stream }) catch {
            serve_connection(io, init.gpa, stream);
        };

        const stream = try server.accept(io);
        defer stream.close(io);

        var in_buffer: [8192]u8 = undefined;
        var out_buffer: [8192]u8 = undefined;

        var conn_reader = stream.reader(io, &in_buffer);
        var conn_writer = stream.writer(io, &out_buffer);

        // will use std.http.Server to handel
        // all the http rules because naah
        // im not doing it manually
        var http = std.http.Server.init(&conn_reader.interface, &conn_writer.interface);

        // here as the documentation says
        // that 'receiveHead' will read
        // and parse request header
        var request = http.receiveHead() catch |err| {
            print("Bad request: {t}\n", .{err});
            continue; // still continue the loop cuz why to stop just for one error
        };

        print("{t} {s}\n", .{ request.head.method, request.head.target });

        // respond will return the status line
        // and keep_alive = false, so we close
        // the connection dter answering
        request.respond("Hello from zig!\n", .{ .keep_alive = false }) catch |err| {
            print("count answer, awww beryy beryyy sad: {t} ", .{err});
        };
    }
}
