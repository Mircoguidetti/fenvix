//C clk=2
module t(input clk, a, input [3:0] d, output reg [3:0] y); wire w = a & !a; int n; always @(w) n = n + 1; assign y = n[3:0]; endmodule
