module t_rdx(input clk, input [3:0] a, b, output [7:0] o, p); assign o = {4{a > b}} & a + b; assign p = a[3] ? a : -b; endmodule
