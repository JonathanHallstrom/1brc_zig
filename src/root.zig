inline fn parseTemperatureFastNonNeg(str: [*]const u8) i16 {
    const short = 10 *% (str[0] -% '0') + str[2] -% '0';
    const long = @as(i16, 100) * (str[0] -% '0') + @as(i16, 10) * (str[1] -% '0') + str[3] -% '0';

    return if (str[1] == '.') short else long;
}

fn parseTemperatureFast(str: [*]const u8) i16 {
    var offs: usize = 0;
    var sign: i16 = 1;
    if (str[0] == '-') {
        @branchHint(.unpredictable);
        sign = -1;
        offs = 1;
    }
    return sign * parseTemperatureFastNonNeg(str[offs..]);
}

fn handleInput(res: *std.StringHashMap(Result), name: []const u8, temperature: i16) void {
    const gop = res.getOrPut(name) catch unreachable;
    if (!gop.found_existing) {
        gop.value_ptr.* = .init();
    }
    gop.value_ptr.addDataPoint(temperature);
}

pub noinline fn processBuffer(buf: []const u8, allocator: std.mem.Allocator) !std.StringHashMap(Result) {
    var res: std.StringHashMap(Result) = .init(allocator);

    var i: usize = 0;
    while (i + 64 <= buf.len) {
        const raw_bytes: @Vector(64, u8) = buf[i..][0..64].*;
        const semicolons: @Vector(64, u8) = @splat(';');
        const newlines: @Vector(64, u8) = @splat('\n');

        var msk: u64 = @bitCast(@select(bool, raw_bytes == semicolons, @as(@Vector(64, bool), @splat(true)), raw_bytes == newlines));

        var name_len = @ctz(msk);
        msk &= msk - 1;
        var line_len = @ctz(msk);
        handleInput(&res, buf[i..][0..name_len], parseTemperatureFast(buf[i..][name_len + 1 ..].ptr));
        i += line_len + 1;

        while (@popCount(msk) >= 3) {
            msk >>= @intCast(line_len + 1);
            name_len = @ctz(msk);
            msk &= msk - 1;
            line_len = @ctz(msk);
            handleInput(&res, buf[i..][0..name_len], parseTemperatureFast(buf[i..][name_len + 1 ..].ptr));
            i += line_len + 1;
        }
    }
    while (i < buf.len) {
        const line_len = std.mem.indexOfScalar(u8, buf[i..], '\n') orelse break;
        const name_len = std.mem.indexOfScalar(u8, buf[i..][0..line_len], ';').?;

        handleInput(&res, buf[i..][0..name_len], parseTemperatureFast(buf[i..][name_len + 1 ..].ptr));

        i += line_len + 1;
    }

    return res;
}

const std = @import("std");
const Result = @import("Result.zig");
