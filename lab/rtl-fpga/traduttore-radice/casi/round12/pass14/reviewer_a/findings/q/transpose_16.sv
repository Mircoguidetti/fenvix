module t(input clk, input [255:0] di, output logic [255:0] q); always_ff @(posedge clk) for(int i=0;i<16;i++) for(int j=0;j<16;j++) q[i*16+j]<=di[j*16+i]; endmodule
