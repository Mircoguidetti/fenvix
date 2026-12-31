//TOP top
module top(input signed [1:0] q, input [1:0] p, input [1:0] a, output logic [3:-4] g, h);
  always_comb begin g = '0; g[2'(q & 2'd0) +: 2] = a; end
  always_comb begin h = '0; h[1:0] = a; end
endmodule
