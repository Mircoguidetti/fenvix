module h1(input clk, input [5:0] d, output reg [5:0] q5);
  function [5:0] f6(input [5:0] x); if (x[0]) f6 = x + 1; endfunction
  always @(negedge clk) q5 <= f6(d);
endmodule
