module q9(input clk, c, input [7:0] a, b, output [7:0] o); logic r; assign r = 1; logic [7:0] q; always_ff @(posedge clk or posedge r) if (r) q <= 7; else q <= q + a; assign o = q; endmodule
