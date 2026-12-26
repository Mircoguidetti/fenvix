module w3(input clk, input [5:0] f, input [2:0] j, output logic b); always_ff @(posedge clk) b <= j<6 ? f[j] : 1'b0; endmodule
