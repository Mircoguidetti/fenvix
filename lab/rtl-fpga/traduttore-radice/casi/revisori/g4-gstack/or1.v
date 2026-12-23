module t(input clk, input rst_a, input rst_b, input a, input [3:0] x, output reg [3:0] q);
  wire rst = rst_a | rst_b;
  always @(posedge clk or posedge rst) if (rst) q <= 4'd5; else if (a) q <= x;
endmodule
