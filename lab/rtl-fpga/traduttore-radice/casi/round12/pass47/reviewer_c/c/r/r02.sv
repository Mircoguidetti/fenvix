// 64 lanes gather/scatter with conflict detection against 64 bank, address per lane, one always_comb with arrays of structs
package gs; typedef struct packed {logic v; logic [5:0] b; logic [8:0] a; logic [31:0] d;} rq_t; typedef struct packed {logic v; logic [5:0] l; logic [8:0] a; logic [31:0] d;} bq_t; endpackage
module r02 import gs::*; #(parameter int L = 32, B = 32) (input logic clk, rst_n, input rq_t [L-1:0] r, output logic [L-1:0] gnt, output bq_t [B-1:0] o, output logic [5:0] nc);
  bq_t q [B]; logic [L-1:0] g; logic [5:0] st;
  always_comb begin int l; g = '0; nc = '0; foreach (q[i]) q[i] = '0; for (int i = 0; i < L; i++) begin l = (i + int'(st)) % L; if (r[l].v && r[l].b < B) begin if (!q[r[l].b[4:0]].v) begin q[r[l].b[4:0]] = '{v: 1'b1, l: 6'(l), a: r[l].a, d: r[l].d}; g[l] = 1; end else if (q[r[l].b[4:0]].a == r[l].a && q[r[l].b[4:0]].d == r[l].d) g[l] = 1; else nc++; end end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin o <= '0; gnt <= '0; st <= 0; end else begin gnt <= g; st <= st == L-1 ? 0 : st + 1; for (int i = 0; i < B; i++) o[i] <= q[i]; end
endmodule
