module uf #(N=16, E=16) (input clk, input [E-1:0] v, input [E-1:0][$clog2(N)-1:0] a, b, output logic [N-1:0][$clog2(N)-1:0] r);
 logic [$clog2(N)-1:0] p [N]; always_comb begin for (int i=0;i<N;i++) p[i] = i; for (int e=0;e<E;e++) if (v[e]) begin automatic logic [$clog2(N)-1:0] x = p[a[e]], y = p[b[e]]; for (int i=0;i<N;i++) if (p[i] == y) p[i] = x; end end
 always_ff @(posedge clk) for (int i=0;i<N;i++) r[i] <= p[i];
endmodule
