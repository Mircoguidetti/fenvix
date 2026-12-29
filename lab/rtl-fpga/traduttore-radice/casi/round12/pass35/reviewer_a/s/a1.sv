module t(input [7:0] a, input signed [3:0] s, output [7:0] y, z); assign y=a<<s; assign z=a>>s; endmodule
