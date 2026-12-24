module u2(input clk, input [1:0] i, input [7:0] a,b, output logic [7:0] q, output logic [7:0] y);
  function automatic [7:0] f(input [7:0] x, input [1:0] j); logic [7:0] t [4]; t[0]=x; t[1]=~x; t[2]=x^8'h11; f = t[j]; endfunction
  function [7:0] g(input [7:0] x, input [1:0] j); reg [7:0] t [0:3]; begin t[0]=x; t[1]=~x; t[2]=x^8'h11; g = t[j]; end endfunction
  always_ff @(posedge clk) q <= f(a, i);
  always_comb y = g(b, i);
endmodule
