// 8x8 crossbar with interfaces, bursts, round robin that keeps the grant until last
interface st_if #(W=512); logic v, r, l; logic [W-1:0] d; logic [2:0] to; logic [W/8-1:0] k; modport m(output v, l, d, to, k, input r); modport s(input v, l, d, to, k, output r); endinterface
module xb #(N=8, W=512)(input logic clk, rst_n, st_if.s i [N], st_if.m o [N]);
  logic [N-1:0] iv, il, ir; logic [N-1:0][W-1:0] id; logic [N-1:0][W/8-1:0] ik; logic [N-1:0][2:0] it; logic [N-1:0][N-1:0] g;
  for (genvar k = 0; k < N; k++) begin assign iv[k] = i[k].v, il[k] = i[k].l, id[k] = i[k].d, ik[k] = i[k].k, it[k] = i[k].to; assign i[k].r = ir[k]; end
  always_comb begin ir = 0; for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) ir[a] |= g[b][a]; end
  for (genvar b = 0; b < N; b++) begin : go logic [2:0] p, c; logic lk; logic [N-1:0] rq; logic ov, ol; logic [W-1:0] od; logic [W/8-1:0] ok; logic [2:0] s; logic f;
    always_comb begin for (int a = 0; a < N; a++) rq[a] = iv[a] && it[a] == b; f = 0; s = 0; if (lk) begin s = c; f = rq[c]; end else for (int a = 0; a < N; a++) if (!f && rq[3'(a) + p]) begin f = 1; s = 3'(a) + p; end g[b] = (f && (!ov || o[b].r)) ? N'(1) << s : '0; end
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin p <= 0; c <= 0; lk <= 0; ov <= 0; end else begin if (|g[b]) begin ov <= 1; ol <= il[s]; od <= id[s]; ok <= ik[s]; c <= s; lk <= !il[s]; if (il[s]) p <= s + 1; end else if (o[b].r) ov <= 0; end
    assign o[b].v = ov, o[b].l = ol, o[b].d = od, o[b].k = ok, o[b].to = 3'(b); end
endmodule
module t #(N=8, W=512)(input logic clk, rst_n, input logic [N-1:0] v, l, r, input logic [N-1:0][W-1:0] d, input logic [N-1:0][2:0] to, input logic [N-1:0][W/8-1:0] k, output logic [N-1:0] ov, ol, rr, output logic [N-1:0][W-1:0] od, output logic [N-1:0][W/8-1:0] ok);
  st_if #(W) i [N] (), o [N] (); xb #(N, W) x(.clk, .rst_n, .i, .o);
  for (genvar g = 0; g < N; g++) begin assign i[g].v = v[g], i[g].l = l[g], i[g].d = d[g], i[g].to = to[g], i[g].k = k[g], rr[g] = i[g].r; assign ov[g] = o[g].v, ol[g] = o[g].l, od[g] = o[g].d, ok[g] = o[g].k, o[g].r = r[g]; end
endmodule
