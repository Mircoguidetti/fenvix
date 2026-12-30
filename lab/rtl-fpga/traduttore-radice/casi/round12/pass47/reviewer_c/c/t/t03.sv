package kk; typedef logic [4:0][4:0][63:0] st_t; 
  function automatic logic [63:0] rl(input logic [63:0] x, input int n); return n == 0 ? x : (x << n) | (x >> (64 - n)); endfunction
  function automatic int rho(input int x, y); int a, b, t; a = 1; b = 0; if (x == 0 && y == 0) return 0; for (int i = 0; i < 24; i++) begin if (a == x && b == y) return ((i + 1) * (i + 2) / 2) % 64; t = b; b = (2 * a + 3 * b) % 5; a = t; end return 0; endfunction
  function automatic logic [63:0] rc(input int r); logic [7:0] l; logic [63:0] k; l = 8'h01; k = '0; for (int i = 0; i <= 7 * r + 6; i++) begin if (i >= 7 * r) k[(1 << (i - 7 * r)) - 1] = l[0]; l = l[7] ? (l << 1) ^ 8'h71 : l << 1; end return k; endfunction
  function automatic st_t round(input st_t a, input logic [63:0] k); st_t b, o; logic [4:0][63:0] c, d; for (int x = 0; x < 5; x++) begin c[x] = '0; for (int y = 0; y < 5; y++) c[x] ^= a[y][x]; end for (int x = 0; x < 5; x++) d[x] = c[(x+4)%5] ^ rl(c[(x+1)%5], 1);
    for (int y = 0; y < 5; y++) for (int x = 0; x < 5; x++) b[(2*x+3*y)%5][y] = rl(a[y][x] ^ d[x], rho(x, y)); for (int y = 0; y < 5; y++) for (int x = 0; x < 5; x++) o[y][x] = b[y][x] ^ (~b[y][(x+1)%5] & b[y][(x+2)%5]); o[0][0] ^= k; return o; endfunction endpackage
module t03 import kk::*; (input logic clk, rst_n, go, input logic [1087:0] d, output logic [255:0] h, output logic rdy); localparam int U = 4; logic [63:0] RC [24]; for (genvar i = 0; i < 24; i++) begin localparam logic [63:0] K = rc(i); assign RC[i] = K; end
  st_t s, n; logic [2:0] c; always_comb begin n = s; for (int i = 0; i < U; i++) n = round(n, RC[5'(int'(c) * U + i)]); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s <= '0; c <= 0; rdy <= 1; end else if (go && rdy) begin s <= s ^ 1600'(d); rdy <= 0; c <= 0; end else if (!rdy) begin s <= n; c <= c + 1; if (c == 5) rdy <= 1; end assign h = s[255:0];
endmodule
