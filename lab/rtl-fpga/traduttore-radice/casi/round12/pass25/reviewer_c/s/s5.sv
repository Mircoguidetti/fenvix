module top(input clk, input x, input [7:0] d, output reg [7:0] q, r);
  function [7:0] f(input x, input [7:0] d); reg [7:0] t; begin if (x) t = d; f = t; end endfunction
  always @(posedge clk) q <= f(x, d);
  always @(posedge clk) r <= f(!x, d + 1);
endmodule
