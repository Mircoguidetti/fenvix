module c(input a, input [1:0] b, output y); assign y = a ^ (b == 2); endmodule
module t_insta2(input clk, input [11:0] a, output [3:0] o); c u[3:0](.a(a[3:0]), .b(a[11:4]), .y(o)); endmodule
