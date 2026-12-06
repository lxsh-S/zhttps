const std = @import("std");
const allocprint = std.fmt.allocPrint;

pub const Response = struct {
    status: std.http.Status = .ok,
    body: []const u8,
};

fn query_value(arena: std.mem.Allocator, query: []const u8, key: []const u8) !?[]const u8 {
    var pairs = std.mem.splitScalar(u8, query, '&');

    while (pairs.next()) |pair| {
        const k, const v = std.mem.cutScalar(u8, pair, '=') orelse continue;

        if (std.mem.eql(u8, k, key)) {
            return std.Uri.percentDecodeInPlace(try arena.dupe(u8, v));
        }
    }
    return null;
}

pub fn route(arena: std.mem.Allocator, method: std.http.Method, target: []const u8, body: []const u8) !Response {
    const path, const query = std.mem.cutScalar(u8, target, '?') orelse .{ target, "" };

    // '.HEAD' -> to get without the body
    const is_get = method == .GET or method == .HEAD;

    if (std.mem.eql(u8, path, "/")) {
        if (!is_get) {
            return .{ .status = .method_not_allowed, .body = "use GET here\n" };
        }

        return .{ .body = "Welcome! Try /hello?name=Laksh or POST some text to /echo\n" };
    }

    if (std.mem.eql(u8, path, "/hello")) {
        if (!is_get) {
            return .{ .status = .method_not_allowed, .body = "use GET here\n" };
        }

        const name = try query_value(arena, query, "name") orelse "stranger";
        return .{ .body = try allocprint(arena, "Hello, {s}!", .{name}) };
    }

    if (std.mem.eql(u8, path, "/echo")) {
        if (method != .POST) {
            return .{ .status = .method_not_allowed, .body = "use POST here\n" };
        }
        return .{ .body = try allocprint(arena, "You sent {d} bytes: {s}\n", .{ body.len, body }) };
    }
    return .{ .status = .not_found, .body = try allocprint(arena, "Nothing at {s}\n", .{path}) };
}
