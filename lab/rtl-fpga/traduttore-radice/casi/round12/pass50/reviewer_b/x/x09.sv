module x09(input logic [7:0] a, b, output logic [7:0] y, z); logic [3:0][7:0] m; wire [3:0][7:0] w; for (genvar i = 0; i < 4; i++) assign w[i] = m[i] + 8'd1;
 always_comb begin for (int i = 0; i < 4; i++) m[i] = a + 8'(i); y = w[2]; m[2] = b; z = m[2] ^ m[3]; end endmodule
