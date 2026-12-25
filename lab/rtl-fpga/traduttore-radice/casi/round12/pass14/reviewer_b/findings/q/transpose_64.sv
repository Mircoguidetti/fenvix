module t_top(input clk,input [4095:0] a,output logic [4095:0] q);
always_ff @(posedge clk) for(int i=0;i<64;i++) for(int j=0;j<64;j++) q[i*64+j]<=a[j*64+i];
endmodule
