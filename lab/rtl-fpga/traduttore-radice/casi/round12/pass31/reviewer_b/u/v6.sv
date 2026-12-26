module v6(input [2:0][2:0] gr, input [2:0][1:0] dst, output logic [2:0] rdy); always_comb foreach(rdy[n]) rdy[n]= dst[n]<3 ? gr[dst[n]][n] : 1'b0; endmodule
