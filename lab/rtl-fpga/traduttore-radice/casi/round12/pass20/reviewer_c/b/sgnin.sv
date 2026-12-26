module s(input [7:0] a, output [7:0] y); assign y = a; endmodule
module t_sgnin(input clk, input signed [3:0] a, output [7:0] o); s u(a, o); endmodule
