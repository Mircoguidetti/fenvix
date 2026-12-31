//TOP top
module top(input signed [1:0] q, input [1:0] p, input [1:0] a, output logic [8:1] g, h);
  always_comb begin g = '0; g[2'(p ^ p) + 1 +: 2] = a; end
  always_comb begin h = '0; h[2:1] = a; end
endmodule
