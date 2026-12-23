module x_chosen_same(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) q <= {d === (a ? 8'b000x0000 : 8'b000x0000), c};
endmodule
