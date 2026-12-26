//C clk=2
module t(input clk, a, input [3:0] d, output reg [3:0] y); wire w; assign w = (d ^ d) != 0; always @(w) y = 7; endmodule
