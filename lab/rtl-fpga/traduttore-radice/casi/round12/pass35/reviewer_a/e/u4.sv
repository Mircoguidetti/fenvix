module m(output real r, input [7:0] y); assign r=y; endmodule
module t(input clk, input [7:0] a, output [7:0] y); real r[2]; m u(r[0],a); m v(r[1],~a); assign y=int'(r[0])+int'(r[1]); endmodule
