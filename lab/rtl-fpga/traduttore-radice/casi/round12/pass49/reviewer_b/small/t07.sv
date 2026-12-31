//T t
// issue queue: N entries, 4 enqueue, 8 wakeups, 4 selects oldest first by position, compaction with shift
module t(input clk, rst, input [3:0] ev, input [3:0][7:0] s1, s2, dd, input [3:0] r1, r2, input [7:0] wv, input [7:0][7:0] wt, output logic [3:0] iv, output logic [3:0][7:0] id, output logic full);
 localparam N = 8; typedef struct packed {logic v; logic [7:0] a, b, d; logic ra, rb;} e_t; e_t q [N], w [N]; logic [N-1:0] g; logic [2:0] c; logic [$clog2(N):0] n;
 always_comb begin w = q; for (int i = 0; i < N; i++) for (int k = 0; k < 8; k++) if (wv[k]) begin if (q[i].a == wt[k]) w[i].ra = 1; if (q[i].b == wt[k]) w[i].rb = 1; end end
 always_comb begin c = 0; g = 0; iv = 0; id = '0; for (int i = 0; i < N; i++) if (w[i].v && w[i].ra && w[i].rb && c < 4) begin g[i] = 1; iv[c[1:0]] = 1; id[c[1:0]] = w[i].d; c = c + 1; end end
 always_ff @(posedge clk) begin : u e_t t [N]; int k; k = 0; for (int i = 0; i < N; i++) t[i] = '0; for (int i = 0; i < N; i++) if (w[i].v && !g[i]) begin t[k] = w[i]; k++; end
  for (int i = 0; i < 4; i++) if (ev[i] && k < N) begin t[k] = '{1'b1, s1[i], s2[i], dd[i], r1[i], r2[i]}; k++; end if (rst) for (int i = 0; i < N; i++) t[i] = '0; for (int i = 0; i < N; i++) q[i] <= t[i]; n <= rst ? 0 : k; end
 assign full = n > N - 4;
endmodule
