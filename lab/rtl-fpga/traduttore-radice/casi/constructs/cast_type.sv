module cast_type(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  typedef logic signed [5:0] t; always @(posedge clk) q <= t'(d) + 16'sd1;
endmodule

