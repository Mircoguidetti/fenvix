module signed_part_select(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) q <= e[7:4] + e[3:0] + $signed(e[7:0]);
endmodule

