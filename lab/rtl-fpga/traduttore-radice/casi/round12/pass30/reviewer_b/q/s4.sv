// t - clk=2
module t(input clk, input [7:0] x, input signed [7:0] y, input [2:0] s, output reg signed [15:0] o); reg signed [15:0] t; always @* begin case(s) 0:t=x*y; 1:t=$signed({1'b0,x})*y; 2:t=y>>>x[2:0]; 3:t=(y+x)>>1; 4:t=-y; 5:t=y<0?-y:y; 6:t={y,x}>>>4; 7:t=y*8'sd3-$signed(x[3:0]); endcase o=t; end endmodule
