module x9(input [3:0][7:0] g, input [1:0] s, output logic [0:7] y); always_comb foreach(y[i]) y[i]=g[s][i]; endmodule
