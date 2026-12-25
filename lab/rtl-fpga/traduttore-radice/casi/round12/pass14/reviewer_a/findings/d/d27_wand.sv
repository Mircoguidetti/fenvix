module t(input clk, input [3:0] a,b, output tri0 [3:0] o, output [3:0] p); assign o = a[0] ? b : 4'bz; trireg [3:0] z; assign p = a & b; endmodule
