module t(input [3:0] a, b, output y, z, w); assign y = a == b ? 1 : 'x; assign z = a ==? 4'b1x0x; assign w = a !=? 4'b0??1; endmodule
