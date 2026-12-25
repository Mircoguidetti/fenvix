module t1(input clk, input [9:0] i, input [7:0] d, input [255:0] en, output logic [255:0] q); always_ff @(posedge clk) for (int k=0;k<256;k++) if (en[k]) q[i+k] <= d[k%8]; endmodule
