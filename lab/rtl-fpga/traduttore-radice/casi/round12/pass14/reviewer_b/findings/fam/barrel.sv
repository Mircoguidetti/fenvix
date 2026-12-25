module t_barrel(input clk,input [127:0] d,input [$clog2(128)-1:0] s,output logic [127:0] q);
always_ff @(posedge clk) for(int i=0;i<128;i++) q[i]<=d[(i+s)%128];
endmodule
