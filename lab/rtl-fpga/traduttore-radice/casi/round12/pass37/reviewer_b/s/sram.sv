module sram(input clk,input [3:0] ce,we,input [3:0][13:0] a,input [3:0][255:0] d,input [31:0] be,output logic [3:0][255:0] q);
 for(genvar b=0;b<4;b++) begin:k logic [255:0] m[16384]; always_ff @(posedge clk) if(ce[b]) begin if(we[b]) for(int i=0;i<32;i++) if(be[i]) m[a[b]][8*i+:8]<=d[b][8*i+:8]; else; q[b]<=m[a[b]]; end end
endmodule
