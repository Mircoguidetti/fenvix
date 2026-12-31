//TOP top
module top(input [3:0] i, input [2:0] r, input [7:0] a, output logic [5*13-1:0] g, h);
  logic [5-1:0][13-1:0] v; int k;
  always_comb begin v = '0; v[r][i] = a[0]; g = v; end
  always_comb begin h = '0; k = 32'(i); if (r < 5 && k < 13) h[r * 13 + k] = a[0]; end
endmodule
