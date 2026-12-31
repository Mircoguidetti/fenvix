//C w1 clk=2
module w1(input clk, input [7:0][128:0] f, input [2:0] s, output logic [128:0] o); always_ff @(posedge clk) o <= f[s]; endmodule
