module w4(input clk, input [5:0] f, input [2:0] j, input e, output logic b); always_ff @(posedge clk) if(j<6 && f[j]) b <= e; endmodule
