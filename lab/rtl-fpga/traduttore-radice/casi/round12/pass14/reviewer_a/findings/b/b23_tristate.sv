module t(input clk, input [7:0] a, input e, output wire [7:0] b); assign b = e ? a : 8'bz; assign b = e ? 8'bz : ~a; endmodule
