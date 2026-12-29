module t(input [15:0] d, input [2:0] i, output [7:0] q); wire [0:15] e=d; genvar g; generate for (g=0;g<8;g=g+1) assign q[g] = e[g+i]; endgenerate endmodule
