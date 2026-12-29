module t(input clk, input [3:0] a, inout [3:0] b, output [3:0] y); assign b=a[0]?a:'z; assign y=b; endmodule
