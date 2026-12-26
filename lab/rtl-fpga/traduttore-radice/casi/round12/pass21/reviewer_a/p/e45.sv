
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 assign g=$bits(int'(a))+$left(s)+$size(a)+$high(b)+$low(b)+$increment(s); assign h=32+31+8+7+0+1;
endmodule
