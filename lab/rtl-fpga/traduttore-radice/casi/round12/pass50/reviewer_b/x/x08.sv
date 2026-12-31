typedef struct packed { logic [3:0] h, l; } s_t; module x08(input logic [7:0] a, b, output logic [7:0] y, z); s_t m [3]; wire [3:0] w = m[1].h + 4'd1;
 always_comb begin for (int i = 0; i < 3; i++) m[i] = a + 8'(i); y = w; m[1].l = b[3:0]; z = m[1] ^ y; m[1].h = b[7:4]; end endmodule
