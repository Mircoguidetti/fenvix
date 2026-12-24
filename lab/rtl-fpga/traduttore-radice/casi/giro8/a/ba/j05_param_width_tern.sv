module j05_param_width_tern #(parameter W = 4)(input clk, input [W-1:0] x, output reg [7:0] q); always @(posedge clk) q <= (W > 8) ? x[W-1 -: 8] : {{(8-W){1'b0}}, x}; endmodule
