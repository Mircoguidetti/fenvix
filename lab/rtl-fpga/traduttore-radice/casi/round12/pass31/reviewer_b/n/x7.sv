module x7(input [3:0][7:0] g, input [1:0] s, output logic [7:0] y); always_comb for(int i=7;i>=0;i--) y[i]=g[s][i]; endmodule
