module concat_replicate_nested(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) q <= {2{{2{c[1:0]}}, {4{a}}}};
endmodule

