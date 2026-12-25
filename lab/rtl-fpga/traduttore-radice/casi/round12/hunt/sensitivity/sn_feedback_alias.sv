module fb(input [7:0] a, i, output logic [7:0] y, z); always_comb begin z = i ^ 1; y = a + 1; end endmodule
module sn_feedback_alias(input clk, input [7:0] a, output [7:0] y, z); fb u(a, y, y, z); endmodule
