module w2(input clk, input [5:0] f, input [2:0] j, output logic b); always_ff @(posedge clk) if(j<6) b <= f[j]; else b<=0; endmodule
