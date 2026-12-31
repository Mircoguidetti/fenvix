//TOP top
module top(input [1:0] i, input [1:0] r, input [7:0] a, output logic [2*5-1:0] g, h);
  logic [2-1:0][5-1:0] v; int k;
  always_comb begin v = '0; v[r][1:0] = a[1:0]; g = v; end
  always_comb begin h = '0; k = 32'(i); if (r < 2 && k < 5) h[r * 5 +: 2] = a[1:0]; end
endmodule
