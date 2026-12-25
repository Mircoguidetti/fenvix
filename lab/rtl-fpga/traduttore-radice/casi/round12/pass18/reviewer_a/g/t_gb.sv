module t_gb(input clk, input [7:0] a, output [7:0] y);
  reg [7:0] v = 7; reg en = 1; always @(en or a) if (en) v = 1; assign y = v + a;
endmodule
