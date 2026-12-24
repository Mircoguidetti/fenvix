module t1(input clk, input [7:0] d, input [7:0] g, output reg q);
  typedef logic signed [7:0] t8;
  wire signed [7:0] w = d;
  always @(posedge clk) q <= w[7:4] > w[3:0];
endmodule
