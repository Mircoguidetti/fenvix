module x03(input logic [7:0] a, b, output logic [7:0] y, z); logic [7:0] m [2][3]; logic [7:0] w [3][2]; for (genvar i = 0; i < 2; i++) for (genvar j = 0; j < 3; j++) assign w[j][i] = m[i][j] + 8'd1;
 always_comb begin for (int i = 0; i < 2; i++) for (int j = 0; j < 3; j++) m[i][j] = a + 8'(i*3+j); y = w[2][0]; m[0][2] = b; z = m[1][0] ^ m[0][2]; end endmodule
