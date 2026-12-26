// t - clk=2
module t(input clk, input [7:0] x, y, input [2:0] s, output reg [7:0] u); reg [7:0] t; always @* begin case(s[1:0]) 0:t=x+0; 1:t=x+1; 2:t=x+2; 3:t=x+3; endcase u=t>127?8'd127:t<8?8'h80:t; end endmodule
