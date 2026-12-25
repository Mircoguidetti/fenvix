module aw(input [3:0] a, output [4:0] y); wire [4:0] c; assign c[4:1] = c[3:0] & a; assign c[0]=a[0]; assign y=c; endmodule
