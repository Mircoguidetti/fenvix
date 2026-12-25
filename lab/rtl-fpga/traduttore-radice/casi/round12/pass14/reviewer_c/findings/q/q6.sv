module q6(input clk, c, input [7:0] a, b, output [7:0] o); wire k = 1; logic [7:0] q; initial if (k) q <= 9; always_ff @(posedge clk) q <= q + a; assign o = q; endmodule
