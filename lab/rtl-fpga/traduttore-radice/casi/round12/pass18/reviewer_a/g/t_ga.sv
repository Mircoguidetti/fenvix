module t_ga(input clk, input [7:0] a, output [7:0] y);
  reg [7:0] v = 7; parameter P = 3; always @(P) v = P; assign y = v;
endmodule
