//TOP top
module top(input [3:0] i, input [1:0] r, input [7:0] a, output logic [3*10-1:0] g, h);
  logic [3-1:0][10-1:0] v; int k;
  always_comb begin v = '0; v[r][i] = a[0]; g = v; end
  always_comb begin h = '0; k = 32'(i); if (r < 3 && k < 10) h[r * 10 + k] = a[0]; end
endmodule
