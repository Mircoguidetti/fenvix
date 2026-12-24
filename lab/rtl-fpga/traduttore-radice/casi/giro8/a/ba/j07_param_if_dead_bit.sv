module j07_param_if_dead_bit #(parameter W = 4)(input clk, input [W-1:0] x, output reg q); always @(posedge clk) if (W > 4) q <= x[W - 5]; else q <= ^x; endmodule
