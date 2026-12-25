module v3(input clk, c, input [7:0] a, b, output [7:0] o); logic [7:0] q; initial repeat (8) q <= q + 1; always_ff @(posedge clk) q <= q + a; assign o = q; endmodule
