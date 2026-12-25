module l4(input clk, input a, b, input [3:0] d, output logic [3:0] y);
  logic [3:0] w;
  always_comb begin automatic logic [3:0] u; if (a) u = {w[2:0], b}; y = a ? u : d; end
  always_comb w = {y[2:0], d[1]} & {4{b}};
endmodule
