//C clk=2
module t(input clk, a, input [3:0] d, output reg [3:0] y); wire w = a & !a; reg [3:0] m[4]; always @(w) for (int i=0;i<4;i++) m[i] = i+3; assign y = m[d[1:0]]; endmodule
