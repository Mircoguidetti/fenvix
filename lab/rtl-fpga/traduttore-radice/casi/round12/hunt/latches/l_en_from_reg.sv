module l_en_from_reg(input clk, input [3:0] d, output logic [3:0] q, output logic [1:0] c); always_ff @(posedge clk) c <= c + 1; always_latch if (c == 2) q = d; endmodule
