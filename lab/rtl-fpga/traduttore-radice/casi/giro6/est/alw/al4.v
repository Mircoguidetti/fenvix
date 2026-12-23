// funzione che legge una variabile del modulo; funzione che non legge niente
module al4(input clk, input a, output reg q, output reg r);
  reg y, z;
  function f(input d); f = a ^ d; endfunction
  function g(input d); g = ~d; endfunction
  always @(*) y = f(1'b1);
  always @(*) z = g(1'b0);
  always @(posedge clk) begin q <= y; r <= z; end
endmodule
