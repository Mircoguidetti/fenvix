//C clk=2
module sub #(parameter int N = 1)(input [15:0] a, output logic [15:0] y); always_comb begin y = 0; repeat (4'(N) * 4'd3) y = y + a; end endmodule
module v3(input clk, input [15:0] a, output [15:0] y, z); sub #(9) s0(a, y); sub #(10) s1(a, z); endmodule
