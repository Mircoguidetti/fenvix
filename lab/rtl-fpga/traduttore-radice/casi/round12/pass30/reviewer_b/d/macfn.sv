// t - clk=2
`define FF(q,d,r) always_ff @(posedge clk or negedge rst_n) if(!rst_n) q<=r; else q<=d;
`define SEL(x,i,w) x[(i)*(w)+:(w)]
module t(input clk,rst_n,input [31:0] a,input [1:0] i,j,output logic [31:0] o,output logic [7:0] p); logic [31:0] n; `FF(o,n,32'hcafe0000) always_comb begin n=o; `SEL(n,i,8)=`SEL(a,j,8)+`SEL(o,2'd3-i,8); `SEL(n,{1'b0,j[0]},16)^=16'h1; end `FF(p,`SEL(n,j,8)^(p<<1)^(p[7]?8'h1d:8'h0),'1) endmodule
