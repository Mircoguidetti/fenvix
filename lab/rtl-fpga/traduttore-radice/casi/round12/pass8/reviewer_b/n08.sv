module t(input clk, input [63:0] a, input signed [63:0] sa, input [31:0] b, output [63:0] y1,y2,y3,y4, output [9:0] z);
 assign y1=a<<64'h1_0000_0004; assign y2=a>>64'h1_0000_0004; assign y3=sa>>>64'h1_0000_0004; assign y4={a[31:0],b}>>64'h1_0000_0004;
 assign z = 10'(b[31:0]<<64'h1_0000_0004);
endmodule
