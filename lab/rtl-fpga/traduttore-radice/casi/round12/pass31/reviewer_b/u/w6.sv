module w6(input [5:0] f, input [2:0] j, output logic b); always_comb begin b=0; if(j<6) b = f[j]; end endmodule
