//C clk=2
module late_l2(input clk, a, output reg h, output [3:0] y); logic w; assign w = a & !a; reg [3:0] g; initial g = 2; always @(w) g = 3;  assign y = g; wire o = ^g; always @(posedge clk) h <= o; endmodule
