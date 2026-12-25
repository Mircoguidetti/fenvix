module t(input clk, input [4095:0] di, output logic [4095:0] q); always_ff @(posedge clk) for(int i=0;i<64;i++) for(int j=0;j<64;j++) q[i*64+j]<=di[j*64+i]; endmodule
