module a5(input clk, input [3:0] a, b, input s, output logic [3:0] y, z);
  function [3:0] f(input [3:0] x, input e); reg [3:0] t; begin if (e) t = x + 1; f = e ? t : x; end endfunction
  always @* y = f(a, s);
  always @(posedge clk) if (s) z <= f(b, a[0]);
endmodule
