module c(input logic [7:0] i, output logic [7:0] o); assign o = i * 3; endmodule
module x10(input logic [7:0] a, b, output logic [7:0] y, z); logic [7:0] m [2][2], w [2][2]; for (genvar i = 0; i < 2; i++) for (genvar j = 0; j < 2; j++) c u(m[i][j], w[j][i]);
 always_comb begin m[0][0] = a; m[0][1] = a + 1; m[1][0] = a + 2; m[1][1] = 0; y = w[0][1]; m[1][0] = b; z = m[1][0]; end endmodule
