module unique_if_begin_two(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) unique if (a) q <= d; else begin q <= 9; if (b) q <= c; end
endmodule
