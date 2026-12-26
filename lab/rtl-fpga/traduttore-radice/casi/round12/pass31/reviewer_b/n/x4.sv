module x4(input [3:0][2:0] gr, input [2:0][1:0] dst, output logic [2:0] rdy); always_comb begin rdy='0; for(int n=0;n<3;n++) for(int k=0;k<4;k++) if (dst[n]==k) rdy[n]=gr[k][n]; end
endmodule
