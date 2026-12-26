module c(input a, input [1:0] b, output y); assign y = a ^ (b == 2); endmodule
module t_insta(input clk, input [7:0] a, output [3:0] o); c u[0:3](a[3:0], a, o); endmodule
