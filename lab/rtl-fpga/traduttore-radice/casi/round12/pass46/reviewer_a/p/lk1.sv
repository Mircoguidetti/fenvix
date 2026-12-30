module lk1(input clk, a, b, input [2:0] h, t, i, input signed [19:0] d, e, output logic signed [19:0] o, output logic [2:0] p, output logic [2:0] u);
 typedef struct packed {logic signed [19:0] d; logic v; logic [2:0] nx; logic [2:0] c;} e_t; e_t q [8], s [8], cur;
 always_comb begin q = s; cur = s[i]; p = h; q[h] = '{d: $signed({cur.d[10:0], q[i].d[19:11]}), v: b, nx: t, c: cur.c + 1}; if (b) begin q[i].nx = p; end o = q[t].d; u = cur.c; end
 always_ff @(posedge clk) if (a | b) s <= q;
endmodule
