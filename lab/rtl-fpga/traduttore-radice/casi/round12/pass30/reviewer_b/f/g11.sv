// t - clk=2
module t(input clk, input [3:0] a, output [3:0] y, output [7:0] z); wire [3:0] w; assign w[0]=a[0]; assign w[1]=w[0]^a[1]; assign w[2]=w[1]^a[2]; assign w[3]=w[2]^a[3]; assign y=w; tri1 [7:0] pu; assign pu = a[0]? {a,a} : 8'hzz; assign z=pu; endmodule
