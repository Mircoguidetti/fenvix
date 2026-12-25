module k_neg_only(input clk, input [7:0] d, output logic [7:0] a); always_ff @(negedge clk) a <= a + d; endmodule
