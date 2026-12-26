module u(input clk, input [7:0] x, input c, output logic [7:0] q = 5); always_ff @(posedge clk) if (c) q <= x; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u i(clk, a, c, o); logic [7:0] z = 5; always_ff @(posedge clk) if (c) z <= a; assign e = z;
endmodule
