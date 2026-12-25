module x18(input clk, c, input [7:0] a, b, output [7:0] o); logic [15:0] m; assign o = m[7:0] ^ m[15:8]; always_ff @(posedge clk) m[(a[1:0] + 2) * 4 +: 4] <= b[3:0]; endmodule
