// sensitivity lists that miss a signal read in a function of a package / another signal through a constant parameter port
package pk; function automatic logic [3:0] g(input logic [3:0] x); g = x + 1; endfunction endpackage
module sub(input logic k, input logic [3:0] a, b, output logic [3:0] y);
  always @(k) y = pk::g(a) ^ b;
endmodule
module f1(input clk, input logic [3:0] a, b, output logic [3:0] y, z, w);
  sub u(1'b1, a, b, y);
  localparam P = 1; wire k2 = P;
  function [3:0] f(input z); reg [3:0] l; begin l = a; f = l ^ {4{z}}; end endfunction
  always @(k2) w = f(k2);
  always @(a) z = f(1'b1);
endmodule
