const std = @import("std");
const zig_1brc = @import("zig_1brc");

pub fn main() !void {
    const allocator = std.heap.smp_allocator;

    var args = try std.process.argsWithAllocator(allocator);
    defer args.deinit();

    const process_name = args.next().?;

    const file_name = args.next() orelse {
        std.debug.print("usage: {s} <path/to/input>\n", .{process_name});
        return;
    };

    var file = try std.fs.cwd().openFile(file_name, .{});
    defer file.close();

    const file_stats = try file.stat();

    const mapped = try std.posix.mmap(null, file_stats.size, std.posix.PROT.READ, .{ .TYPE = .PRIVATE }, file.handle, 0);
    defer std.posix.munmap(mapped);

    var results = try zig_1brc.processBuffer(mapped, allocator);
    defer results.deinit();

    var stdout_buffer: [4096]u8 = undefined;
    var stdout = std.fs.File.stdout().writer(&stdout_buffer);
    var iter = results.iterator();
    while (iter.next()) |entry| {
        try stdout.interface.print("{s}: {f}\n", .{ entry.key_ptr.*, entry.value_ptr.* });
    }
}
