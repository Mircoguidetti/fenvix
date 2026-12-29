module b1(input clk,input [4095:0] d,en,output logic [4095:0] q); always_ff @(posedge clk) for(int i=0;i<4096;i++) if(en[i]) q[i]<=d[i]; endmodule
