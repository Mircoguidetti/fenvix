module x05(input logic [7:0] a, b, input logic [1:0] k, output logic [7:0] y, z); logic [7:0] m [4], w [4], v [4]; for (genvar i = 0; i < 4; i++) begin assign w[i] = m[i] + 8'd1; assign v[i] = w[3-i] ^ 8'h3; end
 always_comb begin for (int i = 0; i < 4; i++) m[i] = a + 8'(i); y = v[1]; m[2] = b; z = v[1] + m[k]; end endmodule
