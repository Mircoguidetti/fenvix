module v7(input [4:0][4:0] gr, input [2:0] s, output logic [4:0] rdy); always_comb foreach(rdy[n]) rdy[n]= s<5 ? gr[s][n] : 1'b0; endmodule
