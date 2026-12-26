// t - clk=2
module t(input clk, input [7:0] x, y, input [2:0] s, output reg [7:0] u); reg [7:0] t; always @* begin case(s) 0:t=x+0; 1:t=x+1; 2:t=x+2; 3:t=x+3; 4:t=x+4; 5:t=x+5; 6:t=x+6; 7:t=x+7; endcase if(t>127) u=127; else if(t<8) u=8; else u=t; end endmodule
