// elastic pipeline with generate, stage type, stall and flush, bubble collapse; bypass network; per-lane valid; for loops with labels and disable
module stg #(parameter type T = logic, parameter bit BUB = 1) (input logic clk, rst_n, fl, iv, output logic ir, input T d, output logic ov, input logic ordy, output T q);
  assign ir = BUB ? ordy | ~ov : ordy; always_ff @(posedge clk, negedge rst_n) if (!rst_n) ov <= 1'b0; else if (fl) ov <= 1'b0; else if (ir) ov <= iv; always_ff @(posedge clk) if (iv & ir) q <= d; endmodule
module g09 #(parameter N = 5) (input logic clk, rst_n, fl, iv, output logic ir, input logic [3:0] k, input logic [3:0][15:0] x, output logic ov, input logic ordy, output logic [3:0][15:0] y, output logic [3:0] fk, output logic found);
  typedef struct packed { logic [3:0] k; logic [3:0][15:0] x; } t_t; t_t p [N+1]; logic [N:0] v, r; t_t c [N];
  assign p[0] = '{k: k, x: x}, v[0] = iv, ir = r[0], r[N] = ordy, ov = v[N], y = p[N].x;
  for (genvar s = 0; s < N; s++) begin : g always_comb begin c[s] = p[s]; case (s % 3) 0: for (int l = 0; l < 4; l++) c[s].x[l] = p[s].x[l] + 16'(l * s) + 16'(p[s].k); 1: c[s].x = {p[s].x[2:0], p[s].x[3]}; default: for (int l = 0; l < 4; l++) c[s].x[l] ^= p[s].x[3 - l] >> s; endcase end
    stg #(.T(t_t), .BUB(s != 2)) u (.clk, .rst_n, .fl, .iv(v[s]), .ir(r[s]), .d(c[s]), .ov(v[s+1]), .ordy(r[s+1]), .q(p[s+1])); end
  always_comb begin fk = '0; found = 0; begin : srch for (int s = N; s > 0; s--) begin if (v[s] && p[s].k == k) begin fk = 4'(s); found = 1; disable srch; end end end end
endmodule
