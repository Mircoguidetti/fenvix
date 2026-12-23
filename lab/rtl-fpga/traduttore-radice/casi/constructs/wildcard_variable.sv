module wildcard_variable(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) q <= {d ==? 8'b1xx0_01x1, d !=? {4'b1z0x, 4'd3}, d};
endmodule

