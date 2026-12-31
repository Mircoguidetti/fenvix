// Reed-Solomon encoder over GF(256), 16 bytes in a clock, matrices worked out by constant functions, syndromes
package gf_pkg;
  typedef logic [7:0] gf_t;
  function automatic gf_t gmul(input gf_t a, b); gf_t p; logic [8:0] x; p = 0; x = {1'b0, a}; for (int i = 0; i < 8; i++) begin if (b[i]) p ^= x[7:0]; x = x << 1; if (x[8]) x ^= 9'h11d; end return p; endfunction
  function automatic gf_t gpow(input int n); gf_t r; r = 1; for (int i = 0; i < n % 255; i++) r = gmul(r, 8'h02); return r; endfunction
  typedef gf_t [4:0] gen_t;
  function automatic gen_t genpoly(); gen_t g; g = '0; g[0] = 1; for (int i = 0; i < 4; i++) for (int j = 4; j >= 0; j--) g[j] = gmul(g[j], gpow(i)) ^ (j > 0 ? g[j-1] : 8'h0); return g; endfunction
  localparam gen_t G = genpoly();
endpackage
module a07 import gf_pkg::*; (input logic clk, rst_n, input logic v, sop, input gf_t d [16], input gf_t [15:0] rx, output gf_t [3:0] par, output gf_t syn [4], output logic bad);
  gf_t [3:0] st, nx;
  always_comb begin
    nx = sop ? '0 : st;
    for (int i = 0; i < 16; i++) begin automatic gf_t fb = d[i] ^ nx[3]; for (int j = 3; j > 0; j--) nx[j] = nx[j-1] ^ gmul(fb, G[j]); nx[0] = gmul(fb, G[0]); end
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) st <= '0; else if (v) st <= nx;
  assign par = st;
  for (genvar s = 0; s < 4; s++) begin : gs
    localparam gf_t R = gpow(s); gf_t h;
    always_comb begin h = sop ? '0 : syn[s]; foreach (rx[i]) h = gmul(h, R) ^ rx[i]; end
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) syn[s] <= '0; else if (v) syn[s] <= h;
  end
  always_comb begin bad = 0; foreach (syn[i]) bad |= |syn[i]; end
endmodule
