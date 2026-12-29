module t(input [0:63] d, input [2:0] i, output [0:63] q); genvar g; generate for (g=0;g<8;g=g+1) assign q[g*8 +: 8] = d[((g+i)%8)*8 +: 8]; endgenerate endmodule
