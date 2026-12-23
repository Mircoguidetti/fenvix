module cfy2_m #(parameter K = 1)(input logic [7:0] d, output logic [7:0] q); generate if (K) assign q = d + 1; else assign q = d - 1; endgenerate endmodule
module cfy2(input logic clk, input logic [7:0] d, output logic [7:0] q, output logic zz);
  function [1:0] enc(input [3:0] n); case (n) 1: enc = 1; 2: enc = 2; endcase endfunction
  cfy2_m #(.K(enc(8))) u(d, q);
  always_ff @(posedge clk) zz <= ~zz;
endmodule
