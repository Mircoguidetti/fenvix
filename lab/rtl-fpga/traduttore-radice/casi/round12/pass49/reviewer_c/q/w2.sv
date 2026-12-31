//C w2 clk=2
module w2(input clk, input [7:0][3:0][128:0] f, input [2:0] s, input [1:0] t, input e, output logic [1:0][128:0] o); always_ff @(posedge clk) if (e) begin o[0] <= f[s][t]; end else o[1] <= f[~s][t]; endmodule
