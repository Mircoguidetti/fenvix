`define SZ 1
// elastic pipeline N deep, ready goes through all of it, wide struct payload, parity checked in each stage, flush by a tag
module t28 #(parameter int N = `ifdef SZ `SZ `else 4 `endif, W = 256) (input logic clk, rst_n, input logic v, input logic [W-1:0] d, input logic [3:0] t, output logic r, input logic fl, input logic [3:0] ft, output logic ov, output logic [W-1:0] o, output logic [3:0] ot, input logic ordy, output logic er, output logic [$clog2(N+1)-1:0] n);
  typedef struct packed { logic [3:0] t; logic p; logic [W-1:0] d; } b_t; b_t s [N]; logic [N-1:0] vv, k, e; logic [N:0] rd; assign rd[N] = ordy; for (genvar i = 0; i < N; i++) begin : g assign rd[i] = !vv[i] || rd[i+1], k[i] = fl && s[i].t == ft, e[i] = vv[i] & (^{s[i].d, s[i].p});
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) vv[i] <= 0; else if (rd[i]) vv[i] <= i == 0 ? v : vv[(i+N-1)%N] & ~k[(i+N-1)%N]; else if (k[i]) vv[i] <= 0; always_ff @(posedge clk) if (rd[i]) if (i == 0) s[i] <= '{t, ^d, d}; else s[i] <= s[(i+N-1)%N]; end
  assign r = rd[0], ov = vv[N-1] & ~k[N-1], o = s[N-1].d, ot = s[N-1].t; always_ff @(posedge clk) er <= |e; always_comb begin n = 0; for (int i = 0; i < N; i++) n += vv[i]; end
endmodule
