module v4(input clk, c, input [7:0] a, b, output [7:0] o); logic [7:0] q; initial q <= 3; always_ff @(posedge clk) repeat (3) q <= {q[6:0], c}; assign o = q; endmodule
