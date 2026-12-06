const std = @import("std");
const routes = @import("routes.zig");

pub fn serve_request(arena: std.mem.Allocator, request: *std.http.Server.Request) !void {
    const method = request.head.method;

    // we copy the target now only
    const target = try arena.dupe(u8, request.head.target);

    var body: []const u8 = "";
    if (method == .POST) {
        var body_buffer: [1024]u8 = undefined;
        const body_reader = try request.readerExpectContinue(&body_buffer);
        body = body_reader.allocRemaining(arena, .limited(64 * 1024)) catch |err| switch (err) {
            error.StreamTooLong => {
                std.debug.print("{t} {s} -> 413 (body too big)\n", .{ method, target });
                return request.respond("That's too much text huh: limit is 64kb.\n", .{ .status = .payload_too_large, .keep_alive = false });
            },
            else => return err,
        };
    }

    const response = try routes.route(arena, method, target, body);

    std.debug.print("{t} {s} -> {d}\n", .{ method, target, @backingInt(response.status) });

    try request.respond(response.body, .{
        .status = response.status,
        .extra_headers = &.{.{ .name = "content-type", .value = "text/plain; charset=utf-8" }},
    });
}
