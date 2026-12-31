//TOP top
module top(input [1:0] i, r, input c, a, output logic [9:0] g, h);
  logic [1:0][4:0] v; int k;
  always_comb begin v = '0; v[r][{c, 1'b1}] = a; g = v; end
  always_comb begin h = '0; k = 32'({c, 1'b1}); if (r < 2) h[r * 5 + k] = a; end
endmodule
