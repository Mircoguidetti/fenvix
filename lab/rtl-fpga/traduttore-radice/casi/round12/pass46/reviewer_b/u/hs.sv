module hs #(N=64, B=16) (input clk, input [N-1:0] v, input [N-1:0][$clog2(B)-1:0] k, output logic [B-1:0][$clog2(N):0] c, output logic [N-1:0][$clog2(N):0] r);
 logic [$clog2(N):0] cnt [B];  // how many of each kind, and the place of each one among its own kind
 always_comb begin foreach (cnt[b]) cnt[b] = '0; for (int i = 0; i < N; i++) begin r[i] = cnt[k[i]]; if (v[i]) cnt[k[i]] = cnt[k[i]] + 1'b1; end foreach (cnt[b]) c[b] = cnt[b]; end
endmodule
