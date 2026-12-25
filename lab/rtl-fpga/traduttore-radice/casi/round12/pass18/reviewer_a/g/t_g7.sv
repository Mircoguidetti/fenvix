module t_g7(input clk, input [7:0] a, output [7:0] y);
  reg [1:0] m = 0; reg [7:0] v = 7; always @(*) v = m; assign y = v ^ a;
endmodule
