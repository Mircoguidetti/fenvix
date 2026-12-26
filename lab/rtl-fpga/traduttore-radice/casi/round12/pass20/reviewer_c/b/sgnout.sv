module s(input [3:0] a, output signed [3:0] y); assign y = a; endmodule
module t_sgnout(input clk, input [3:0] a, output [7:0] o); s u(a, o); endmodule
