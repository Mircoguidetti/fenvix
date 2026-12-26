module v8 #(parameter N=5)(input [3:0][N-1:0] g, input [1:0] s, output logic [N-1:0] y); always_comb foreach(y[n]) y[n]= g[s][n]; endmodule
