// t - clk=2
module t(input clk, input [3:0] r, input [1:0] p, output reg [3:0] g); reg [3:0] k; integer i; reg f; always @* begin g=0; f=0; for(i=0;i<4;i=i+1) begin k=(p+i)%4; if(r[k]&&!f) begin g[k]=1; f=1; end end end endmodule
