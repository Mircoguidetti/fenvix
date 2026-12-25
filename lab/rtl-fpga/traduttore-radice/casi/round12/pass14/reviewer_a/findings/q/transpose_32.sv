module t(input clk, input [1023:0] di, output logic [1023:0] q); always_ff @(posedge clk) for(int i=0;i<32;i++) for(int j=0;j<32;j++) q[i*32+j]<=di[j*32+i]; endmodule
