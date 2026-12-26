// t - clk=2
module t(input clk, input [15:0] a, output reg [4:0] n, output reg [15:0] y); reg [15:0] t; always @* begin n=0; t=a; if(t[15:8]==0) begin n=n+8; t=t<<8; end if(t[15:12]==0) begin n=n+4; t=t<<4; end if(t[15:14]==0) begin n=n+2; t=t<<2; end if(!t[15]) begin n=n+1; t=t<<1; end if(a==0) n=16; y=t; end endmodule
