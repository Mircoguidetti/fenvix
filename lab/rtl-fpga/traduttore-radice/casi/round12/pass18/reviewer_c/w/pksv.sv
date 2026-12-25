module t(input clk, input [7:0] a, output [15:0] z); typedef logic [7:0] b_t; wire [15:0] x = b_t'({<<{a}}); assign z = x; endmodule
