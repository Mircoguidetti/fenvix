// nested interfaces with parameters, modport expressions, arrays of interfaces passed down with slices, functions in interfaces, typedef from interface param
interface reqi #(parameter int AW = 8, DW = 32, parameter type tag_t = logic [2:0]) (input logic clk, rst_n);
  logic v, r, we; logic [AW-1:0] a; logic [DW-1:0] d; logic [DW/8-1:0] be; tag_t t; logic rv; logic [DW-1:0] rd; tag_t rt; logic [3:0] outst;
  wire fire = v & r; always_ff @(posedge clk or negedge rst_n) if (!rst_n) outst <= 0; else outst <= outst + (fire & ~we) - rv;
  modport m (output v, we, a, d, be, t, input r, rv, rd, rt, outst); modport s (input v, we, a, d, be, t, fire, output r, rv, rd, rt);
endinterface
module bnk #(parameter AW = 4) (input logic clk, rst_n, reqi.s p); localparam W = $bits(p.d); logic [W-1:0] m [2**AW]; logic [1:0] pv; logic [W-1:0] r1; logic [$bits(p.t)-1:0] t1;
  assign p.r = ~(pv[0] & p.a[0]); always_ff @(posedge clk) begin if (p.fire & p.we) for (int i = 0; i < W/8; i++) if (p.be[i]) m[p.a[AW-1:0]][8*i+:8] <= p.d[8*i+:8]; r1 <= m[p.a[AW-1:0]]; t1 <= p.t; p.rd <= r1; p.rt <= t1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv <= 0; else pv <= {pv[0], p.fire & ~p.we}; assign p.rv = pv[1]; endmodule
module ic #(parameter N = 2, K = 2) (input logic clk, rst_n, reqi.s i [N], reqi.m o [K]);
  logic [N-1:0][K-1:0] w, g; logic [N-1:0] iv; logic [N-1:0][$clog2(N)+$bits(i[0].t)+$bits(i[0].a)+$bits(i[0].d)+$bits(i[0].be):0] pl; logic [K-1:0] last; logic [K-1:0] orr, orv; logic [K-1:0][$bits(o[0].rt)-1:0] ort; logic [K-1:0][$bits(o[0].rd)-1:0] ord;
  for (genvar n = 0; n < N; n++) begin : gi always_comb for (int k = 0; k < K; k++) w[n][k] = i[n].v && i[n].a[$bits(i[n].a)-1 -: $clog2(K)] == k; assign pl[n] = {i[n].we, i[n].a, i[n].d, i[n].be, $clog2(N)'(n), i[n].t}; assign i[n].r = |(g[n] & orr);
    always_comb begin i[n].rv = 0; i[n].rd = '0; i[n].rt = '0; for (int k = 0; k < K; k++) if (orv[k] && ort[k][$bits(o[0].rt)-1 -: $clog2(N)] == n) begin i[n].rv = 1; i[n].rd |= ord[k]; i[n].rt |= ort[k][$bits(i[n].rt)-1:0]; end end end
  for (genvar k = 0; k < K; k++) begin : go assign orr[k] = o[k].r, orv[k] = o[k].rv, ort[k] = o[k].rt, ord[k] = o[k].rd;
    always_comb begin for (int n = 0; n < N; n++) g[n][k] = 0; for (int n = 1; n <= N; n++) if (w[(n + last[k]) % N][k]) begin g[(n + last[k]) % N][k] = 1; break; end end
    always_comb begin o[k].v = 0; {o[k].we, o[k].a, o[k].d, o[k].be, o[k].t} = '0; for (int n = 0; n < N; n++) if (g[n][k]) begin o[k].v = 1; {o[k].we, o[k].a, o[k].d, o[k].be, o[k].t} = pl[n]; end end
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) last[k] <= 0; else for (int n = 0; n < N; n++) if (g[n][k] & orr[k]) last[k] <= n; end
endmodule
module g02 (input logic clk, rst_n, input logic [1:0] v, we, input logic [1:0][4:0] a, input logic [1:0][15:0] d, input logic [1:0][1:0] be, input logic [1:0][2:0] t, output logic [1:0] r, rv, output logic [1:0][15:0] rd, output logic [1:0][2:0] rt, output logic [1:0][3:0] os);
  reqi #(.AW(5), .DW(16)) c [2] (.clk, .rst_n); reqi #(.AW(5), .DW(16), .tag_t(logic [3:0])) b [2] (.clk, .rst_n);
  for (genvar i = 0; i < 2; i++) begin : g assign c[i].v = v[i], c[i].we = we[i], c[i].a = a[i], c[i].d = d[i], c[i].be = be[i], c[i].t = t[i], r[i] = c[i].r, rv[i] = c[i].rv, rd[i] = c[i].rd, rt[i] = c[i].rt, os[i] = c[i].outst; bnk m (.clk, .rst_n, .p(b[i])); end
  ic x (.clk, .rst_n, .i(c), .o(b));
endmodule
