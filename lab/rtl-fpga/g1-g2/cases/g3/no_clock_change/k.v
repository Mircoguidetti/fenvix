module k(input clk, input [7:0] a, input [7:0] b, output [7:0] sum, output more, output reg [7:0] q);
  assign sum = a + b + q; assign more = a > b; initial q = 0; always @(posedge clk) q <= sum;
endmodule
