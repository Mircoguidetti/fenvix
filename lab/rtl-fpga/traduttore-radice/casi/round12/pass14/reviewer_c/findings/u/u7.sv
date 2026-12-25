module u7(input clk, c, input [7:0] a, b, output [7:0] o); logic e; logic [7:0] n = 0; always_latch if (clk) e = a[0]; always @(posedge e) n <= n + 1; assign o = n; endmodule
