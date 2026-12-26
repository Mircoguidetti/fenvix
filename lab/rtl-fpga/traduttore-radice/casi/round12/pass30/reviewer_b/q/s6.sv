// t - clk=2
module t(input clk, input [7:0] x, input signed [7:0] y, input [0:0] s, output reg [7:0] u); reg signed [15:0] t; always @* begin case(s) 0:t=x*y; 1:t=x+y; endcase if(t>127) u=127; else if(t<-128) u=8'h80; else u=t[7:0]; end endmodule
