// 256-entry x 64 table with valid bits CAM: 256 comparators, priority
module b2(input clk,rst,input we,input [7:0] wa,input [31:0] k,input [31:0] s,output logic hit,output logic [7:0] ix,output logic [31:0] q);
 logic [31:0] key[256],dat[256]; logic [255:0] vl,m; always_ff @(posedge clk) if(rst) vl<='0; else if(we) begin vl[wa]<=1; key[wa]<=k; dat[wa]<=k^s; end
 always_comb begin for(int i=0;i<256;i++) m[i]=vl[i]&&key[i]==s; hit=|m; ix='0; for(int i=255;i>=0;i--) if(m[i]) ix=8'(i); end always_ff @(posedge clk) if(hit) q<=dat[ix];
endmodule
