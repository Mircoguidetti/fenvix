module top(input clk, input x, input [7:0] d, output reg [7:0] q, r);
  function [7:0] f(input [7:0] d); reg [7:0] t; integer i; begin t = d; for (i = 0; i < 8; i = i + 1) t = {t[6:0], t[7] ^ t[4]}; f = t; end endfunction
  always @(posedge clk) q <= f(d);
  always @(posedge clk) r <= f(d + 1);
endmodule
