// loops of 300 and 1000 rounds as people write them: neighbours, bytes, reversed, two at a time, tables, with functions
module L1 #(parameter N = 300, B = 125) (input logic clk, input logic [N-1:0] x, input logic [8*B-1:0] p, input logic [8:0] s, output logic [N-1:0] a, b, c, e, output logic [8*B-1:0] q, output logic [B-1:0] par, output logic [7:0] xr, output logic [N/2-1:0] h, output logic [7:0] t [N]);
  always_comb for (int i = 0; i < N; i++) if (i > 0) a[i] = x[i-1]; else a[i] = x[N-1];
  always_comb for (int i = 0; i < N; i++) b[N-1-i] = x[i]; always_comb begin c = '0; for (int i = 0; i < N - 1; i++) c[i] = x[i] & x[i+1]; end
  always_comb begin xr = '0; for (int i = 0; i < B; i++) begin q[8*i +: 8] = p[8*(B-1-i) +: 8]; par[i] = ^p[8*i+7 -: 8]; xr ^= p[i*8 +: 8]; end end
  always_comb for (int i = 0; i < N; i += 2) h[i/2] = x[i] ^ x[i+1]; function automatic logic [N-1:0] rev(input logic [N-1:0] v); for (int k = N; k > 0; k--) rev[N-k] = v[k-1]; endfunction assign e = rev(x);
  always_ff @(posedge clk) for (int i = 0; i < N; i++) if (s == i) t[i] <= p[7:0]; else if (i != 0 && s == i - 1) t[i] <= t[i-1];
endmodule
