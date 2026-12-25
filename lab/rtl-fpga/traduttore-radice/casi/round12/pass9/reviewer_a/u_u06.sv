module t(input clk, input [63:0] a, b, output [63:0] y1,y2,y3,y4,y5,y6,y7);
 assign y1 = a << 64'h1_0000_0004; assign y2 = a >> 64'h1_0000_0004; assign y3 = $signed(a) >>> 64'h1_0000_0004; assign y4 = (a >> 64'h1_0000_003f) + 64'(a[62]);
 assign y5 = {a[31:0],b[31:0]} << 64'h1_0000_0004; assign y6 = {a[31:0],b[31:0]} >> 64'h1_0000_0004; assign y7 = {a[31:0] >> 64'h1_0000_0004, a[31:0] << 64'h1_0000_0004};
endmodule
