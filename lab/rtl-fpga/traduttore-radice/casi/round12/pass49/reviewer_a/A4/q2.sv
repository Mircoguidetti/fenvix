//TOP top
module top(input [1:0] i, input [2:0] r, input [7:0] a, output logic [5*3-1:0] g, h);
  logic [5-1:0][3-1:0] v; int k;
  always_comb begin v = '0; v[r][i] = a[0]; g = v; end
  always_comb begin h = '0; k = 32'(i); if (r < 5 && k < 3) h[r * 3 + k] = a[0]; end
endmodule
