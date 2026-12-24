module f2(input clk, input logic [3:0] a, b, output logic [3:0] y, z);
  // full list: no NOTE is right
  wire k = 1'b1;
  function [3:0] f(input [3:0] x, input e); reg [3:0] l; begin l = x; f = l ^ {4{e}}; end endfunction
  always @(k or a) y = f(a, k);
  always @(a or b) z = f(a, b[0]);
endmodule
