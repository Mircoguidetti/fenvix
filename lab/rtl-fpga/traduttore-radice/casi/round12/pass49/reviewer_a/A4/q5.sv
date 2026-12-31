//TOP top
module top(input [1:0] i, input [1:0] r, input [7:0] a, output logic [3*5-1:0] g, h);
  logic [3-1:0][5-1:0] v; int k;
  always_comb begin v = '0; v[r][i +: 2] = a[1:0]; g = v; end
  always_comb begin h = '0; k = 32'(i); if (r < 3 && k < 5) h[r * 5 + k +: 2] = a[1:0]; end
endmodule
