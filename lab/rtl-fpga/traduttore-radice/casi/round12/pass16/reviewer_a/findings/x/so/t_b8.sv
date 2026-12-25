module t_b8(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] g, b; always_comb begin b[7] = a[7]; for (int i = 6; i >= 0; i--) b[i] = b[i+1] ^ a[i]; end assign o = b; endmodule
