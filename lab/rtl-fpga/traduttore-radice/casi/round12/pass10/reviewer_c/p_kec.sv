module p_kec(input clk, input ld, input [1599:0] d, output logic [1599:0] s);
 logic [63:0] A [5][5], B [5][5], C [5], D [5];
 function automatic [63:0] rl(input [63:0] x, input int n); rl = n == 0 ? x : (x << n) | (x >> (64 - n)); endfunction
 always_comb begin for (int x = 0; x < 5; x++) for (int y = 0; y < 5; y++) A[x][y] = s[64*(5*y + x) +: 64];
  for (int x = 0; x < 5; x++) C[x] = A[x][0] ^ A[x][1] ^ A[x][2] ^ A[x][3] ^ A[x][4];
  for (int x = 0; x < 5; x++) D[x] = C[(x+4)%5] ^ rl(C[(x+1)%5], 1);
  for (int x = 0; x < 5; x++) for (int y = 0; y < 5; y++) B[y][(2*x + 3*y) % 5] = rl(A[x][y] ^ D[x], (x*7 + y*11) % 64); end
 always_ff @(posedge clk) if (ld) s <= d; else for (int x = 0; x < 5; x++) for (int y = 0; y < 5; y++) s[64*(5*y + x) +: 64] <= B[x][y] ^ (~B[(x+1)%5][y] & B[(x+2)%5][y]);
endmodule
