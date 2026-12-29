module t(input signed [7:0] a, input [3:0] b, output [15:0] y, z, w); assign y = a >>> b[1:0]; assign z = b[0] ? a : 8'd1; assign w = {a} + a; endmodule
