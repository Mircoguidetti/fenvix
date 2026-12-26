// c4 gated enables with unsized concat
module t(input [7:0] a, b, output logic [15:0] g, h); assign g = {a, b} & {{8{a[0]}}, {8{b[0]}}} | 16'(a[1]) << 15; assign h = {a[0] ? a : 8'h0, b[0] ? b : 8'h0} | {a[1], 15'b0}; endmodule
