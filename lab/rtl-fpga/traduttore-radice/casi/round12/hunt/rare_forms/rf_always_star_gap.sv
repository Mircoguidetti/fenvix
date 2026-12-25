module rf_always_star_gap(input clk, input [3:0] a, b, output logic [3:0] q); always @(a or b) q = a ^ b; endmodule
