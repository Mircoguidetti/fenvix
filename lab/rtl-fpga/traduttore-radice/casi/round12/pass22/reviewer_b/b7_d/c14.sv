module t(input clk, input [3:0] a, output [3:0] y,z); wire [3:0] c; assign c[0]=a[0]; assign c[3:1]=c[2:0]&a[3:1]; assign y=c; assign z={z[2:0],1'b1}&a; endmodule
