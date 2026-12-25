module q4(input clk, c, input [7:0] a, b, output [7:0] o); wire k = 1; logic [7:0] x, q; initial x = k ? 5 : 6; initial q = x + 1; always_ff @(posedge clk) q <= q + a; assign o = q; endmodule
