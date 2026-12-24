module c #(parameter I = 0, N = 4)(input clk, input d, input [N-1:0] x, output reg y); always @(posedge clk) if (I == 0) y <= d; else y <= x[I - 1]; endmodule
module j03_gen_param_child(input clk, input d, input [3:0] x, output [3:0] q); c #(0) a0(clk, d, x, q[0]); c #(1) a1(clk, d, x, q[1]); endmodule
