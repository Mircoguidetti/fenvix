module t(input clk, input a, input [3:0] x, output [3:0] y); reg [3:0] n = 4'd1; always @(posedge clk) if (a) n <= x;  assign y = n; 
 reg [3:0] k = 4'd6; reg [3:0] h; initial h = 4'd7; assign w = k[0]; wire w; output [3:0] z; assign z = k ^ h; endmodule
