module t(input clk,input rst_n,input we,input [7:0] a,input [3:0] be,input [31:0] d,input [7:0] ra,output logic [31:0] q); logic [31:0] r[128];
for(genvar i=0;i<128;i++) for(genvar b=0;b<4;b++) always_ff @(posedge clk or negedge rst_n) if(!rst_n) r[i][8*b+:8]<=0; else if(we&&a==i&&be[b]) r[i][8*b+:8]<=d[8*b+:8];
always_ff @(posedge clk) q<=r[ra]; endmodule