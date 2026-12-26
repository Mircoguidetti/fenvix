module t_asg(input clk, input [7:0] a, output [7:0] o); wire c2 = ~clk; wire c3 = ~c2; logic [7:0] q, r; always @(posedge clk) q <= a; always @(posedge c3) r <= q; assign o = r; endmodule
