// e8 pragma comments in odd place
module t(input [7:0] a, output logic [7:0] g, h); (* keep = 1 *) wire [7:0] x /* verilator public */ = a; assign g = x; assign h = a; endmodule
