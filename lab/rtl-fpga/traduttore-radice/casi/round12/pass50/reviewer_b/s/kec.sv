module kec #(parameter R=SIZE)(input logic clk, v, input logic [1599:0] i, output logic [1599:0] o);
  typedef logic [4:0][4:0][63:0] st_t; 
  function automatic st_t rnd(st_t a, logic [63:0] rc); logic [4:0][63:0] c, d; st_t b, r; int x, y, t, n; for (int k = 0; k < 5; k++) c[k] = a[0][k] ^ a[1][k] ^ a[2][k] ^ a[3][k] ^ a[4][k]; for (int k = 0; k < 5; k++) d[k] = c[(k+4)%5] ^ {c[(k+1)%5][62:0], c[(k+1)%5][63]};
    for (int j = 0; j < 5; j++) for (int k = 0; k < 5; k++) a[j][k] ^= d[k]; b = '0; b[0][0] = a[0][0]; x = 1; y = 0; for (int s = 0; s < 24; s++) begin n = ((s+1)*(s+2)/2) % 64; b[(2*x+3*y)%5][y] = (a[y][x] << n) | (a[y][x] >> (64-n)); t = y; y = (2*x+3*y)%5; x = t; end
    for (int j = 0; j < 5; j++) for (int k = 0; k < 5; k++) r[j][k] = b[j][k] ^ (~b[j][(k+1)%5] & b[j][(k+2)%5]); r[0][0] ^= rc; return r; endfunction
  st_t s; always_comb begin s = i; for (int k = 0; k < R; k++) s = rnd(s, 64'h8000000080008081 >> k); end
  always_ff @(posedge clk) if (v) o <= s;
endmodule
