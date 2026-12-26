module w3(input clk, input [7:0] a, input [31:0] n, input [63:0] b, output [7:0] y0, y1, y2, y3, output [31:0] y4, y5, output [63:0] y6, y7);
assign y0 = a << n; assign y1 = a >> n; assign y2 = $signed(a) >>> n; assign y3 = a << b; assign y4 = n << b; assign y5 = n >> b[40:3]; assign y6 = b << b; assign y7 = $signed(b) >>> n;
endmodule
