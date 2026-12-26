module x5 #(parameter N=3,M=4)(input [M-1:0][N-1:0] gr, input [N-1:0][1:0] dst, output [N-1:0] rdy); for(genvar n=0;n<N;n++) assign rdy[n]=gr[dst[n]][n];
endmodule
