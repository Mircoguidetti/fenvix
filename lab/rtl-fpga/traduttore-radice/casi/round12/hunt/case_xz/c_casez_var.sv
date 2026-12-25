module c_casez_var(input clk, input [3:0] a, b, input s, output logic [1:0] o); wire [3:0] pat = s ? 4'b1z0z : b; always_comb casez (a) pat: o = 1; b: o = 2; default: o = 3; endcase endmodule
