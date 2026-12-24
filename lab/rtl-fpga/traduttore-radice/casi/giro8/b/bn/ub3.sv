module ub3(input clk, input a, input b, input [4:0] x, output reg [39:0] w);
  wire z = a ? b : 1'bz;
  always @(posedge clk) w <= b ? 4'd2 ** {1'b1, x} : {39'd0, (z === 1'bz)};
endmodule
