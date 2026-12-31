//TOP top
module top(input [0:0] r, input [1:0] j, input [2:0] a, output logic [17:0] g, h);
  logic [1:0][2:0][2:0] v;                              // two rows of three numbers of three bits: j = 3 is no number
  always_comb begin v = '0; v[r][j][2:1] = a[1:0]; g = v; end
  always_comb begin h = '0; if (j < 3) h[r * 9 + j * 3 + 1 +: 2] = a[1:0]; end
endmodule
