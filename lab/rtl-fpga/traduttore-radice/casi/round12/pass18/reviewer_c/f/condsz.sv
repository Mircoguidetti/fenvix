module t(input clk, input [3:0] a, b, input c, output [7:0] x, y, z); assign x = (c ? a : b) + (a + b); assign y = {(c ? a : b) + 4'd15}; assign z = c ? a - b : 8'd1; endmodule
