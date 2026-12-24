module ub1(input clk, input a, input b, input [4:0] x, output reg r, output reg [39:0] w);
  wire z = a ? b : 1'bz;
  always @(posedge clk) r <= (z === 1'bz);
  always @(posedge clk) w <= (4'd2 ** {1'b1, x}) ^ {39'd0, r};
endmodule
