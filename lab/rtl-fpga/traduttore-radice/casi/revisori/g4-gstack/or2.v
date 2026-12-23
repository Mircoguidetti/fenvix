module t(input clk, input rst_n, input clr, input a, input [3:0] x, output reg [3:0] q);
  wire r_n = rst_n & ~clr;
  always @(posedge clk or negedge r_n) if (!r_n) q <= 4'd5; else if (a) q <= x;
endmodule
