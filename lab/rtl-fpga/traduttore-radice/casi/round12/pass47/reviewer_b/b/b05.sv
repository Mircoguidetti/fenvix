// issue queue with age matrix, wakeup, select two, array of structs, compaction
module b05 #(parameter int D = 6) (input logic clk, rst, input logic push, input logic [3:0] s1, s2, dst, input logic r1, r2, input logic [1:0] wk_v, input logic [1:0][3:0] wk, input logic [1:0] rdy, output logic full, output logic [1:0] iss_v, output logic [1:0][3:0] iss_d, output logic [2:0] cnt);
  typedef struct packed {logic v; logic [3:0] dst; struct packed {logic [3:0] t; logic r;} [1:0] s;} ent_t;
  ent_t q [D], n [D]; logic [D-1:0] can; logic [1:0][2:0] pick;
  function automatic logic hit(logic [3:0] t); hit = 0; for (int i = 0; i < 2; i++) hit |= wk_v[i] && wk[i] == t; endfunction
  always_comb begin
    foreach (q[i]) can[i] = q[i].v && (q[i].s[0].r || hit(q[i].s[0].t)) && (q[i].s[1].r || hit(q[i].s[1].t));
    iss_v = 0; pick = '1; iss_d = '0;
    for (int p = 0, k = 0; p < 2; p++) for (int i = 0; i < D; i++) if (rdy[p] && can[i] && !iss_v[p] && !(p == 1 && iss_v[0] && pick[0] == i)) begin iss_v[p] = 1; pick[p] = 3'(i); iss_d[p] = q[i].dst; k++; end
  end
  always_comb begin int w; w = 0; n = '{default: '0};
    for (int i = 0; i < D; i++) begin if (!q[i].v || iss_v[0] && pick[0] == i || iss_v[1] && pick[1] == i) continue; n[w] = q[i]; for (int k = 0; k < 2; k++) n[w].s[k].r |= hit(q[i].s[k].t); w++; end
    if (push && w < D) begin n[w] = '{v: 1, dst: dst, s: '{'{s2, r2 | hit(s2)}, '{s1, r1 | hit(s1)}}}; w++; end cnt = 3'(w); full = w == D; end
  always_ff @(posedge clk) if (rst) foreach (q[i]) q[i].v <= 0; else q <= n;
endmodule
