module ub6(input clk, input a, input b, input [3:0] c, input [3:0] d, output reg [3:0] q);
  wire z = a ? b : 1'bz;
  reg [7:0] \x-y ;
  always @(posedge clk) begin if (a) \x-y [3:0] <= {3'd0, z === 1'bz}; else \x-y [3:0] <= {3'd1, z === 1'bz}; if (b) \x-y [7:4] <= d; end
  always @(posedge clk) q <= \x-y [7:4];
endmodule
