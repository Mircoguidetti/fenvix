module t_top(input clk,input [4095:0] s,c,output logic [4095:0] v);
always_ff @(posedge clk) for(int i=0;i<4096;i++) if (s[i]) v[i]<=1; else if (c[i]) v[i]<=0;
endmodule
