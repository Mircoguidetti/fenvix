module cas #(parameter type T = logic, parameter bit UP = 1) (input T a, b, output T x, y); logic s; assign s = UP ? a.k > b.k : a.k < b.k; assign {x, y} = s ? {b, a} : {a, b}; endmodule
module t #(parameter N = 8, K = 4, KW = 12, L = $clog2(N)) (input logic clk, input logic [N-1:0][KW-1:0] k, output logic [K-1:0][KW-1:0] ok, output logic [K-1:0][L-1:0] oi);
  typedef struct packed { logic [KW-1:0] k; logic [L-1:0] i; } e_t;
  e_t s [L*(L+1)/2+1][N];
  for (genvar i = 0; i < N; i++) begin : i0 assign s[0][i] = '{k: k[i], i: L'(i)}; end
  for (genvar p = 0; p < L; p++) begin : gp for (genvar q = 0; q <= p; q++) begin : gq
    localparam ST = p*(p+1)/2 + q, H = 1 << (p-q); e_t c [N];
    for (genvar i = 0; i < N; i++) begin : gi if ((i & H) == 0) begin : go cas #(e_t, ((i >> (p+1)) & 1) != 0) u (.a(s[ST][i]), .b(s[ST][i+H]), .x(c[i]), .y(c[i+H])); end end
    if (q == p) begin : rg always_ff @(posedge clk) s[ST+1] <= c; end else begin : wr for (genvar i = 0; i < N; i++) assign s[ST+1][i] = c[i]; end
  end end
  for (genvar i = 0; i < K; i++) begin : o assign ok[i] = s[L*(L+1)/2][i].k, oi[i] = s[L*(L+1)/2][i].i; end
endmodule
