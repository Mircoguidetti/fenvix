module ecc #(parameter int K=32, parameter int P=6) (input clk, input [K-1:0] d, input [K+P:0] flip, output logic [K-1:0] q, output logic se, de);
 typedef logic [K+P:1] cw_t; function automatic bit pow2(int x); return (x & (x-1)) == 0; endfunction
 function automatic cw_t enc(logic [K-1:0] d); cw_t c = 0; int j = 0; for (int i=1;i<=K+P;i++) if (!pow2(i)) c[i] = d[j++]; for (int p=0;p<P;p++) for (int i=1;i<=K+P;i++) if (i[p] && !pow2(i)) c[1<<p] ^= c[i]; return c; endfunction
 function automatic logic [K-1:0] dec(cw_t c); int j; j = 0; dec = '0; for (int i=1;i<=K+P;i++) begin if (pow2(i)) continue; dec[j] = c[i]; j += 1; end endfunction
 logic [K+P:0] w; logic [P-1:0] syn; cw_t f; always_comb begin syn = 0; for (int i=1;i<=K+P;i++) syn ^= {P{w[i]}} & P'(i); f = w[K+P:1]; if (^w && syn != 0 && syn <= K+P) f[syn] = ~f[syn]; end
 always_ff @(posedge clk) begin automatic cw_t e = enc(d); w <= {e, ^e} ^ flip; q <= dec(f); se <= ^w; de <= ~^w & |syn; end
endmodule
