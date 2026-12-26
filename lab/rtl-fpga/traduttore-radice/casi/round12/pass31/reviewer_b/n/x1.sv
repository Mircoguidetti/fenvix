module x1(input [3:0][2:0] gr, input [2:0][1:0] dst, output logic [2:0] rdy); always_comb begin rdy='0; foreach(rdy[n]) rdy[n]=gr[dst[n]][n]; end
endmodule
