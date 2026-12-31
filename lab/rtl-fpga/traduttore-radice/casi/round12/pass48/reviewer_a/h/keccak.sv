module t #(R = 24)(input logic clk, input logic [1599:0] s, output logic [1599:0] o);
 function automatic logic [63:0] rc(input int r); logic [7:0] l; logic [63:0] c; l = 8'h01; c = 0; for (int i = 0; i < 7 * (r + 1); i++) begin if (i >= 7 * r) c[(1 << (i - 7 * r)) - 1] = l[0]; l = {l[6:0], 1'b0} ^ (l[7] ? 8'h71 : 8'h0); end return c; endfunction
 localparam int RO [25] = '{0, 1, 62, 28, 27, 36, 44, 6, 55, 20, 3, 10, 43, 25, 39, 41, 45, 15, 21, 8, 18, 2, 61, 56, 14};
 function automatic logic [63:0] rol(input logic [63:0] x, input int n); return n == 0 ? x : (x << n) | (x >> (64 - n)); endfunction
 function automatic logic [1599:0] round(input logic [1599:0] x, input int r); logic [63:0] a [5][5], b [5][5], c [5], d [5]; for (int i = 0; i < 25; i++) a[i % 5][i / 5] = x[64*i +: 64];
  for (int i = 0; i < 5; i++) c[i] = a[i][0] ^ a[i][1] ^ a[i][2] ^ a[i][3] ^ a[i][4]; for (int i = 0; i < 5; i++) d[i] = c[(i + 4) % 5] ^ rol(c[(i + 1) % 5], 1); for (int i = 0; i < 5; i++) for (int j = 0; j < 5; j++) a[i][j] ^= d[i];
  for (int i = 0; i < 5; i++) for (int j = 0; j < 5; j++) b[j][(2 * i + 3 * j) % 5] = rol(a[i][j], RO[5 * j + i]); for (int i = 0; i < 5; i++) for (int j = 0; j < 5; j++) a[i][j] = b[i][j] ^ (~b[(i + 1) % 5][j] & b[(i + 2) % 5][j]); a[0][0] ^= rc(r);
  for (int i = 0; i < 25; i++) round[64*i +: 64] = a[i % 5][i / 5]; endfunction
 logic [1599:0] x; always_comb begin x = s; for (int r = 0; r < R; r++) x = round(x, r); end always_ff @(posedge clk) o <= x; endmodule
