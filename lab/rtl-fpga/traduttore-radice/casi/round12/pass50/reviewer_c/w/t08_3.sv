`define SZ 3
// CAM of N entries by 48 bits with ternary mask, multi hit, merges as MSHR: struct array, allocate first free by loop, waiters bitmap, fill wakes, 2 lookups per clock
module t08 #(parameter int N = `ifdef SZ `SZ `else 8 `endif, K = 16) (input logic clk, rst_n, input logic [1:0] lv, input logic [1:0][33:0] la, input logic [1:0][3:0] lid, output logic [1:0] lr, lm, input logic fv, input logic [$clog2(N)-1:0] fi, output logic [K-1:0] wake, output logic mv, output logic [33:0] ma, output logic [$clog2(N)-1:0] mi, input logic mr);
  typedef struct packed { logic v, iss; logic [33:0] a; logic [K-1:0] w; } m_t; m_t [N-1:0] t, n;
  always_comb begin n = t; lr = '0; lm = '0; wake = '0;
    if (fv) begin wake = n[fi].w; n[fi].v = 0; n[fi].w = '0; end
    for (int p = 0; p < 2; p++) if (lv[p]) begin automatic logic hit = 0; for (int i = 0; i < N; i++) if (n[i].v && n[i].a == la[p]) begin n[i].w[lid[p]] = 1; hit = 1; end if (hit) begin lr[p] = 1; lm[p] = 1; end else for (int i = 0; i < N; i++) if (!n[i].v) begin n[i] = '{v: 1, iss: 0, a: la[p], w: '0}; n[i].w[lid[p]] = 1; lr[p] = 1; break; end end
    mv = 0; ma = '0; mi = '0; for (int i = N - 1; i >= 0; i--) if (t[i].v && !t[i].iss) begin mv = 1; ma = t[i].a; mi = i; end if (mv && mr) n[mi].iss = 1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) t <= '0; else t <= n;
endmodule
