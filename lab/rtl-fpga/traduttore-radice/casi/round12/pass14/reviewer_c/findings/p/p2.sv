module p2(input clk, c, input [7:0] a, b, output [7:0] o); logic [7:0] m; initial for (int i = 0; i < 8; i++) m[i] <= i[0]; always @(posedge clk) m <= {m[6:0], a[0]}; assign o = m; endmodule
