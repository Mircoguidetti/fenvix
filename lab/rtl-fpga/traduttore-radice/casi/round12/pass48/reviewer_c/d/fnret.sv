package fp; typedef struct packed { logic v; logic [2:0] p; logic [7:0] d; } e_t;
 function automatic e_t best(input e_t [7:0] e, input logic [2:0] st, input logic lim); e_t b; b = '0; for (int i = 0; i < 8; i++) begin automatic int j = (i + int'(st)) % 8; if (!e[j].v) continue; if (lim && i > 5) return b; if (e[j].p == 7) return e[j]; if (!b.v || e[j].p > b.p) b = e[j]; end return b; endfunction
 function automatic void upd(ref e_t [7:0] e, input e_t w); for (int i = 0; i < 8; i++) if (!e[i].v) begin e[i] = w; return; end e[0] = w; endfunction endpackage
module t import fp::*; (input logic clk, rst_n, input e_t w, input logic pop, lim, input logic [2:0] st, output e_t o, output e_t [7:0] sh);
  e_t [7:0] q, n; e_t b;
  always_comb begin n = q; b = best(q, st, lim); if (pop) for (int i = 0; i < 8; i++) if (n[i] == b) begin n[i].v = 1'b0; break; end if (w.v) begin automatic e_t [7:0] t; t = n; upd(t, w); n = t; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= '0; else q <= n;
  assign o = b, sh = q;
endmodule
