//TOP top
module top(input [1:0] i, r, input c, a, output logic [9:0] g, h);
  logic [4:0] v [2]; int k;
  always_comb begin v[0] = 0; v[1] = 0; v[r][c ? i : 2'd3] = a; g = {v[1], v[0]}; end
  always_comb begin h = '0; k = 32'(c ? i : 2'd3); if (r < 2) h[r * 5 + k] = a; end
endmodule
