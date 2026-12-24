module h2(input clk, input en, input [1:0] a, input [5:0] e, output reg [5:0] q5);
  function [5:0] f6(input [5:0] x); if (x[0]) f6 = x + 1; endfunction
  reg [5:0] m[0:3]; reg [1:0] p; always @(posedge clk) p <= a; always @(negedge clk) if (en) m[p] <= e; wire [5:0] t = m[p];
  always @(negedge clk) q5 <= f6((en ? t : t));
endmodule
