module s(input signed [3:0] a, output signed [11:0] b); assign b = a * 5; endmodule
module t(input clk, input [7:0] d, output [15:0] o, output [3:0] p); s u(d, o); s v(d[7:5], p); endmodule
