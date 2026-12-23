module cox5(input logic clk, input logic [7:0] d, output logic [7:0] q, output logic zz);
  function [1:0] enc(input [3:0] n); case (n) 1: enc = 0; 2: enc = 1; 4: enc = 2; endcase endfunction
  parameter N = 8; generate if (enc(N) != 0) assign q = d + 1; else assign q = d - 1; endgenerate
  always_ff @(posedge clk) zz <= ~zz;
endmodule
