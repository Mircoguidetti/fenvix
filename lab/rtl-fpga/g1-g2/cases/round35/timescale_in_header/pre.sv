`include "ts.vh"
`timescale 1ps/1ps
module bfm(output reg done);
  initial begin done = 0; #100000 done = 1; end
endmodule
