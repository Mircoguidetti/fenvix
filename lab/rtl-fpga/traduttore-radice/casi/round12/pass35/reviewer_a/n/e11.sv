module t(input [64:1] d, input [2:0] i, output [64:1] q); genvar g; generate for (g=0;g<8;g=g+1) assign q[g*8+8 -: 8] = d[((g+i)&7)*8+8 -: 8]; endgenerate endmodule
