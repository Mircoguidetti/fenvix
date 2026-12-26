module v3(input [2:0][3:0] f, input [1:0] j, input [1:0] i, output logic b); always_comb if(j!=2'd3) b = f[j][i]; else b=0; endmodule
