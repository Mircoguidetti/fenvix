module c #(parameter W = 4)(input [15:0] v, input [2:0] k, output y); function f(input [2:0] j); f = v[j * W + 1]; endfunction assign y = f(k); endmodule
module n07_fn_idx_two_inst(input clk, input [15:0] v, input [2:0] k, output reg [1:0] q); wire a, b; c #(2) u(v, k, a); c #(3) w(v, k, b); always @(posedge clk) q <= {a, b}; endmodule
