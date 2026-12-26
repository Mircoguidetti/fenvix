module t(input clk, input [31:0] a, b, input [7:0] d, output logic [7:0] y, z, x);
  wire [31:0] w = a / b; wire [31:0] v = (a % b) & 0;
  always @(w) y = d;
  always @(v) z = d;
  function [3:0] f(input [3:0] k); case (k) 0: f = 1; 1: f = 2; default: f = 3; endcase endfunction
  wire [3:0] q = f(d[3:0]); always @(q) x = d;
endmodule
