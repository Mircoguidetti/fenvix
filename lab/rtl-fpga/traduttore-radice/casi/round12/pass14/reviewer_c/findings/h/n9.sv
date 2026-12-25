module n9(input clk, c, input [7:0] a, b, output [7:0] o); wire w = 1; logic [7:0] q = {8{w}}; always @(posedge clk) q <= q + a; assign o = q; endmodule
