module un3(input clk, input [7:0] a, output logic [7:0] q); logic [3:0] g; assign g[2:0] = a[2:0]; initial q = 5; always @(posedge clk iff !g[3]) q <= q + 1; endmodule
