module cfx9(input logic clk, input logic [7:0] d, output logic [7:0] q, output logic zz);
  function [3:0] f(input [3:0] n); f[1:0] = n[1:0]; endfunction
  localparam A = f(3); generate if (A < 4) assign q = d + 1; else assign q = d - 1; endgenerate
  always_ff @(posedge clk) zz <= ~zz;
endmodule
