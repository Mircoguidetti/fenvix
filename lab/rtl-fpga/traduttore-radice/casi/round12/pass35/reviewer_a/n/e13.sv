module t(input [0:63] d, input [2:0] i, output [7:0] q); genvar g; generate for (g=0;g<8;g=g+1) assign q[g] = d[g*8+i]; endgenerate endmodule
