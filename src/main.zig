const std = @import("std");
const print = std.debug.print;

const server = @import("server.zig");

pub fn main(init: std.process.Init) !void {
    try server.run_server(init);

    // const io = init.io;
    //
    // // the address we will be listening on!
    // const address = try std.Io.net.IpAddress.parse("127.0.0.1", 8000);
    //
    // // opening the port
    // // we use '.reuse_address' so that we can run on
    // // the same port without getting an error
    // var server = try address.listen(io, .{ .reuse_address = true });
    //
    // // closing the server when we exit
    // defer server.deinit(io);
    // // listening at....
    // print("The server is listening at http://127.0.0.1:8000\n", .{});
    //
    // // wait for a visitor
    // const stream = try server.accept(io);
    // defer stream.close(io);
    //
    // // the input buffer to hold the incoming
    // // data
    // var in_buffer: [4096]u8 = undefined;
    //
    // // reading the request one line at a time
    // var conn_reader = stream.reader(io, &in_buffer);
    // const in = &conn_reader.interface;
    //
    // // then we print the request line by line until
    // // we reach the end of head
    // while (try in.takeDelimiter('\n')) |line| {
    //     // chop off '\r'
    //     const clean_line = std.mem.trimEnd(u8, line, "\r");
    //
    //     // print the request
    //     print("> {s}\n", .{clean_line});
    //
    //     // stop when the line ends
    //     if (clean_line.len == 0) {
    //         break;
    //     }
    // }
    //
    // // writing buffer
    // var out_buf: [1024]u8 = undefined;
    // var conn_writer = stream.writer(io, &out_buf);
    // const out = &conn_writer.interface;
    //
    // try out.writeAll("HTTP/1.1 200 OK\r\n" ++ "Content-Type: text/plain\r\n" ++ "Content-Length: 13\r\n" ++ "Connection: close\r\n" ++ "\r\n" ++ "Hello, curl!\n");
    // try out.flush();
}
