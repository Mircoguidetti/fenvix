// t - clk=2
module t(input clk, input [7:0] x, input signed [7:0] y, input [2:0] s, output reg [7:0] u); reg signed [15:0] t; always @* begin case(s) 0:t=x*y; 1:t=$signed({1'b0,x})*y; 2:t=y>>>x[2:0]; 3:t=(y+x)>>1; 4:t=-y; 5:t=y<0?-y:y; 6:t={y,x}>>>4; default:t=y*8'sd3-$signed(x[3:0]); endcase u=t>127?8'd127:t<-128?8'h80:t[7:0]; end endmodule
