module a3(input clk, input [7:0] a, output [7:0] z, output reg [7:0] y);
 reg [7:0] r; reg [7:0] k; initial k = 8'h9; initial r = 8'h55; always @(k) r = k + 1; assign z = r; always @(posedge clk) y <= r + a;
endmodule
