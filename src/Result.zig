min: i16,
max: i16,
sum: i32,
count: u32,

const Self = @This();

pub fn init() Self {
    return .{
        .min = std.math.maxInt(i16),
        .max = std.math.minInt(i16),
        .count = 0,
        .sum = 0,
    };
}

pub fn addDataPoint(self: *Self, temperature: i16) void {
    self.max = @max(self.max, temperature);
    self.min = @min(self.min, temperature);
    self.count += 1;
    self.sum += temperature;
}

pub fn combine(self: Self, other: Self) Self {
    return .{
        .sum = self.sum + other.sum,
        .count = self.count + other.count,
        .min = @min(self.min, other.min),
        .max = @max(self.max, other.max),
    };
}

pub fn format(
    self: @This(),
    writer: *std.Io.Writer,
) std.Io.Writer.Error!void {
    try writer.print("{d:.1}/{d:.1}/{d:.1}", .{
        @as(f64, @floatFromInt(self.min)) / 10.0,
        @as(f64, @floatFromInt(self.max)) / 10.0,
        @as(f64, @floatFromInt(self.sum)) / @as(f64, @floatFromInt(self.count)) / 10.0,
    });
}

const std = @import("std");
