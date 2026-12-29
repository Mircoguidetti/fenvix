module s #(parameter W=2)(input clk, input [W-1:0] d); logic [W-1:0] q; always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input [7:0] a, output [7:0] y); defparam u.W = 8; s u(clk, a); assign y = u.q + 1; endmodule
