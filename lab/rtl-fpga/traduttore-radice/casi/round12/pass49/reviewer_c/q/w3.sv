//C w3 clk=2
module w3(input clk, input [7:0][3:0][128:0] f, input [7:0][2:0] s, input [7:0][1:0] t, input [7:0] e, output logic [7:0][128:0] o); always_ff @(posedge clk) for (int d = 0; d < 8; d++) if (e[d]) o[d] <= f[s[d]][t[d]]; endmodule
