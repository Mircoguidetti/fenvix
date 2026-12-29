module t(input clk, input [15:0] d, input [1:0] p, output [3:0] r); wire [0:3][0:3] m = d; assign r = m[p] ^ m[p][0:3]; endmodule
