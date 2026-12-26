// t - clk=2
module t(input clk, input [31:0] a, b, output reg [32:0] s); reg [32:0] c; reg [31:0] g,p; integer i; always @* begin g=a&b; p=a^b; c[0]=0; for(i=0;i<32;i=i+1) c[i+1]=g[i]|(p[i]&c[i]); s={c[32],p^c[31:0]}; end endmodule
