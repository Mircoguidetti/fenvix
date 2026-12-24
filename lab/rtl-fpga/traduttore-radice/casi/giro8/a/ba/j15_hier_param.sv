module c #(parameter [3:0] K = 9)(input [3:0] a, output [3:0] y); assign y = a; endmodule
module j15_hier_param(input clk, input [3:0] a, output logic [7:0] q); wire [3:0] y; c u(a, y); always_ff @(posedge clk) q <= y + u.K; endmodule
