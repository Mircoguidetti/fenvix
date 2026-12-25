module x16(input clk, c, input [7:0] a, b, output [7:0] o); logic [15:0] m; assign o = m[7:0] ^ m[15:8]; always_ff @(posedge clk) m[a[3:0] + 1] <= b[0]; endmodule
