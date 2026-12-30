module t(input clk,rst,we,input [11:0] a,input [31:0] d,input [3:0] be,output logic [31:0] q,output logic [31:0] irq); logic [31:0][31:0] r;
always_ff @(posedge clk or negedge rst) for(int i=0;i<32;i++) if(!rst) r[i]<=32'(i); else begin if(we&&a[11:2]==i) for(int b=0;b<4;b++) if(be[b]) r[i][8*b+:8]<=d[8*b+:8]; if(r[i][31]) r[i][0]<=1; end
always_comb begin q='0; for(int i=0;i<32;i++) if(a[11:2]==i) q=r[i]; for(int i=0;i<32;i++) irq[i]=|r[i][3:0]; end endmodule
