module l_nba(input clk, input en, input [3:0] d, output logic [3:0] q); always @(*) if (en) q <= d; endmodule
