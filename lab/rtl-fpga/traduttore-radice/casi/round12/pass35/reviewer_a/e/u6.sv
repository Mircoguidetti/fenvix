module m(input string s, output [7:0] y); assign y=s.len(); endmodule
module t(input clk, input [7:0] a, output [7:0] y); m u("hello",y); endmodule
