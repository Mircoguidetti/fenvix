module p3(input clk, c, input [7:0] a, b, output [7:0] o); logic [7:0] m [100]; initial for (int i = 0; i < 100; i++) m[i] <= i; always @(posedge clk) m[a[6:0]] <= b; assign o = m[b[6:0]]; endmodule
