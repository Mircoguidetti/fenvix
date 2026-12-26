// t - clk=2
module t(input clk, input [7:0] x, input signed [7:0] y, input [2:0] s, output reg signed [15:0] o, output reg [7:0] u); reg signed [15:0] t; always @* begin t=x*y; o=t; u=t>127?8'd127:t<-128?8'h80:t[7:0]; end endmodule
