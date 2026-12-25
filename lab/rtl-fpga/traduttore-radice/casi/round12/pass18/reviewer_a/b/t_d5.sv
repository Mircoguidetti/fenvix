module t_d5(input clk, input [7:0] a, b, input s, output reg [7:0] y, output [7:0] w);
  always @(posedge clk) y <= #5 a; reg [7:0] z; always @(negedge clk) z <= y; assign w = z;
endmodule
