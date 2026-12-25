module c_case_expr_items(input clk, input [3:0] a, b, c, output logic [2:0] o); always_comb case (a) b: o = 1; c: o = 2; b + c: o = 3; b & c: o = 4; default: o = 5; endcase endmodule
