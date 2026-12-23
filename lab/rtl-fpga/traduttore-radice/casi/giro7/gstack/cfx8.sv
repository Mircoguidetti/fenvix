module cfx8(input logic clk, input logic [7:0] d, output logic [7:0] q, output logic zz);
  function [3:0] f(input [3:0] n); if (n[0]) f = n; endfunction
  localparam A = f(4), B = f(5); generate if (A == 0) assign q = d + B; else assign q = d - 1; endgenerate
  always_ff @(posedge clk) zz <= ~zz;
endmodule
