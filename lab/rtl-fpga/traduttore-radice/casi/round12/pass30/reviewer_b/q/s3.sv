// t - clk=2
module t(input clk, input [7:0] x, input signed [7:0] y, input [0:0] s, output reg signed [15:0] o); reg signed [15:0] t; always @* begin case(s) 0:t=x*y; 1:t=x+y; endcase o=t; end endmodule
