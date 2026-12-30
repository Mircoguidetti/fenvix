module s07 #(parameter D = 16, L = 64) (input logic clk, rst_n, push, pop, input logic [L-1:0][31:0] d, input logic [L-1:0] m, output logic [L-1:0][31:0] q, output logic [L-1:0] qm, output logic [$clog2(D):0] n, output logic e, f);
  typedef struct packed { logic [L-1:0][31:0] d; logic [L-1:0] m; } w_t; w_t s [D]; assign e = n == 0, f = n == D, q = s[0].d, qm = s[0].m;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin n <= 0; for (int i = 0; i < D; i++) s[i].m <= '0; end else begin automatic logic [$clog2(D):0] t = n; if (pop && !e) begin for (int i = 0; i < D - 1; i++) s[i] <= s[i+1]; t = t - 1; end
    if (push && !f) begin for (int l = 0; l < L; l++) if (m[l]) s[t[$clog2(D)-1:0]].d[l] <= d[l]; s[t[$clog2(D)-1:0]].m <= m; t = t + 1; end n <= t; end
endmodule
