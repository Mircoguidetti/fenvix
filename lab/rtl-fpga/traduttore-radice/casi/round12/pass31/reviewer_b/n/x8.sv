module x8(input [3:0][7:0] g, input [1:0] s, output logic [7:0] y); always_comb foreach(y[i]) y[i]=g[1][i]; endmodule
