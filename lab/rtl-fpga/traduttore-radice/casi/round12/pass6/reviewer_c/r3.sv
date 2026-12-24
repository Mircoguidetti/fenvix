module r3(input [1:0] i, j, input a, b, output [3:0] x, y);
  logic [3:0] r[2];
  always_comb begin r[0] = '0; r[0][i] = a; end
  always_comb begin r[1] = '0; r[1][j] = b; end
  assign x = r[0], y = r[1];
endmodule
