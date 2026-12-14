pub const DiceType = enum {
    D4,
    D6,
    D12,
    D20,
    pub fn sides(self: DiceType) u8 {
        return switch (self) {
            .D4 => 4,
            .D6 => 6,
            .D12 => 12,
            .D20 => 20,
        };
    }
    pub fn toSlice(self: DiceType) []const u8 {
        return switch (self) {
            .D4 => "D4",
            .D6 => "D6",
            .D12 => "D12",
            .D20 => "D20",
        };
    }
};
