module function_static(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  function [7:0] f(input [7:0] x); reg [7:0] t; begin if (x[0]) t = x; f = t; end endfunction always @(posedge clk) q <= f(d);
endmodule

