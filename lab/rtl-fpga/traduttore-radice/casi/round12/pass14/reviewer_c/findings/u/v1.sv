module v1(input clk, c, input [7:0] a, b, output [7:0] o); logic [7:0] q; initial begin q <= 1; q <= 2; end always_ff @(posedge clk) q <= q + a; assign o = q; endmodule
