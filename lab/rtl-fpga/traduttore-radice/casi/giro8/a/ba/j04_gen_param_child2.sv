module c #(parameter I = 0, N = 4)(input clk, input d, input [N-1:0] x, output reg y); always @(posedge clk) if (I == 0) y <= d; else y <= x[I - 1]; endmodule
module j04_gen_param_child2(input clk, input d, input [3:0] x, output reg [1:0] q); wire a, b; c #(0) a0(clk, d, x, a); c #(1) a1(clk, d, x, b); always @(posedge clk) q <= {a, b}; endmodule
