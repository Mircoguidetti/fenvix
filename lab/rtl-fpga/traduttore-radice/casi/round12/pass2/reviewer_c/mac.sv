`define SENS b
module mac(input clk, input [3:0] b, output reg [3:0] z);
  always @(`SENS) z = b + 1;
endmodule
