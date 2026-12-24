module t1(input clk, input [7:0] d, output logic [7:0] y);
  function [7:0] f(input [7:0] x); reg [7:0] s [0:1]; begin if (x[0]) s[0] = x; f = s[0]; end endfunction
  assign y = f(d) ^ f(d + 1);
endmodule
