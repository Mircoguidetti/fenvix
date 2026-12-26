//C clk=2
module t(input clk, a, input [3:0] d, output reg [3:0] y); wire [3:0] w; assign w[1:0] = 0; assign w[3:2] = {2{a & ~a}}; always @(w) y = 7; endmodule
