module w1(input [5:0] f, input [2:0] j, output logic b); always_comb if(j<6) b = f[j]; else b=0; endmodule
