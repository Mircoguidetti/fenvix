module unique_if_assert_inside(input clk, input a, input b, input [7:0] d, output reg [15:0] q);
  always @(posedge clk) unique if (a) assert (d != 3); else if (b) q <= d;
endmodule
