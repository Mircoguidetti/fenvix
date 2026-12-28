module alias1(input clk, input [7:0] d, output [7:0] q, output [3:0] h); wire [7:0] w; wire [3:0] hi; assign w=d+1; alias hi=w[7:4]; assign h=hi; assign q=w; endmodule
