module t(input clk, input [31:0] d, output logic [31:0] y); always_ff @(posedge clk) for (int i=0;i<4;i=i+1) for (int j=0;j<2;j++) y[i*8+j*4 +: 4] <= d[i*8 + (1-j)*4 +: 4]; endmodule
