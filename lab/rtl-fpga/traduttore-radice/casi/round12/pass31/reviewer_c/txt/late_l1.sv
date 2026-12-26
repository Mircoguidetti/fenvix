//C clk=2
module t(input clk, a, output reg h, output [3:0] y); logic w; always_comb w = a & !a; reg [3:0] g; always @(w) g = 3; initial g = 2; assign y = g; wire o = ^g; always @(posedge clk) h <= o; endmodule
