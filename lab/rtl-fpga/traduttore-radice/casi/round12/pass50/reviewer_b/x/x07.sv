module x07(input logic [7:0] a, b, input logic [1:0] k, output logic [7:0] y, z); logic [7:0] m [4], w [4]; for (genvar i = 0; i < 4; i++) assign w[i] = m[i] + 8'd1;
 always_comb begin for (int i = 0; i < 4; i++) m[i] = a + 8'(i); y = w[2]; m[k] = b; z = m[3]; end endmodule
