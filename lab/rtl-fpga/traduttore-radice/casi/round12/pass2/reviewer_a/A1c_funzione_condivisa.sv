module A1c_funzione_condivisa(input clk, input en, input [3:0] a, input [3:0] b, input s, output [3:0] q, output reg [3:0] r);
  // una funzione non automatic usata da un processo con clock e da un assign, piu' una porta di clock
  function [3:0] fn(input [3:0] p); reg [3:0] t; begin t = p ^ 4'd5; fn = t + 1; end endfunction
  reg le; always @* if (!clk) le = en; wire g = clk & le;
  always @(posedge g) r <= s ? fn(a) : b;
  assign q = s ? fn(b) : a;
endmodule
