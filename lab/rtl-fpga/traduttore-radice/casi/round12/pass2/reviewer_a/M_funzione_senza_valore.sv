module M_funzione_senza_valore(input clk, input [3:0] a, input [3:0] b, input s, output reg [3:0] q, output reg [3:0] r);
  function [3:0] fn(input [3:0] p); if (p[1]) fn = p + 1; endfunction       // su una strada non da' un valore
  always @(posedge clk) q <= a;
  always @(q) r = fn(b);
endmodule
