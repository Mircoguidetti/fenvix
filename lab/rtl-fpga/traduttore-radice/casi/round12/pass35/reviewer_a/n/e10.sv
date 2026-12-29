module t(input [63:0] d, input [2:0] i, output [63:0] q); genvar g; generate for (g=0;g<8;g=g+1) assign q[g*8+7 -: 8] = d[((g+i)&7)*8+7 -: 8]; endgenerate endmodule
