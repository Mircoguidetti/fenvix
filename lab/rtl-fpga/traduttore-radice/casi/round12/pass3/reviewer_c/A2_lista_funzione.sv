module A2_lista_funzione(input clk, input [3:0] a, output logic [3:0] y);
  wire k = 1'b1;
  function [3:0] f(input z); f = a ^ {4{z}}; endfunction
  always @(k) y = f(k);
endmodule
