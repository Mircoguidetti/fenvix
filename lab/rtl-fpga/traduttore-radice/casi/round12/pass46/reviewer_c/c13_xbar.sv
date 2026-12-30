// crossbar 32x32 of 64 bits, round robin for each output, matrix arbiter for the first ones, skid buffers on the inputs through interfaces
interface sif #(parameter type T = logic [63:0]) (); logic v, r; T d; modport m (output v, d, input r); modport s (input v, d, output r); endinterface
module skid #(parameter type T = logic) (input logic clk, rst_n, sif.s i, sif.m o); T h; logic f; assign i.r = !f, o.v = i.v | f, o.d = f ? h : i.d;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) f <= 0; else if (f) f <= !o.r; else f <= i.v & !o.r;
  always_ff @(posedge clk) if (i.v && i.r) h <= i.d; endmodule
module marb #(parameter N = 32) (input logic clk, rst_n, input logic [N-1:0] r, output logic [N-1:0] g); logic [N-1:0] m [N];
  always_comb for (int i = 0; i < N; i++) begin g[i] = r[i]; for (int j = 0; j < N; j++) if (j != i && r[j] && m[j][i]) g[i] = 0; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) m[i][j] <= i < j; else for (int i = 0; i < N; i++) if (g[i]) for (int j = 0; j < N; j++) begin m[i][j] <= 0; if (i != j) m[j][i] <= 1; end
endmodule
module c13 #(parameter N = 16, O = 4) (input logic clk, rst_n, input logic [N-1:0] iv, output logic [N-1:0] ir, input logic [N-1:0][63:0] id, input logic [N-1:0][$clog2(N)-1:0] dst, output logic [N-1:0] ov, input logic [N-1:0] ordy, output logic [N-1:0][63:0] od);
  typedef struct packed { logic [$clog2(N)-1:0] to; logic [63:0] d; } p_t;
  sif #(p_t) a [N] (), b [N] (); logic [N-1:0] bv, br; p_t [N-1:0] bd; logic [N-1:0][N-1:0] rq, gt;
  for (genvar i = 0; i < N; i++) begin : gi
    assign a[i].v = iv[i], a[i].d = '{to: dst[i], d: id[i]}, ir[i] = a[i].r; skid #(p_t) s (.clk, .rst_n, .i(a[i]), .o(b[i]));
    assign bv[i] = b[i].v, bd[i] = b[i].d; assign b[i].r = br[i];
  end
  always_comb begin br = '0; for (int o = 0; o < N; o++) for (int i = 0; i < N; i++) begin rq[o][i] = bv[i] && bd[i].to == o && (!ov[o] || ordy[o]); if (gt[o][i]) br[i] = 1'b1; end end
  for (genvar o = 0; o < N; o++) begin : go
    if (o < O) marb #(N) m (.clk, .rst_n, .r(rq[o]), .g(gt[o]));
    else begin : rr
      logic [$clog2(N)-1:0] ptr; logic [2*N-1:0] dbl; logic [N-1:0] rot, sel; assign dbl = {rq[o], rq[o]} >> ptr; assign rot = dbl[N-1:0], sel = rot & -rot; assign gt[o] = (sel << ptr) | (sel >> (N - ptr));
      always_ff @(posedge clk or negedge rst_n) if (!rst_n) ptr <= 0; else for (int i = 0; i < N; i++) if (gt[o][i]) ptr <= i + 1;
    end
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) ov[o] <= 0; else if (!ov[o] || ordy[o]) ov[o] <= |gt[o];
    always_ff @(posedge clk) if (|gt[o]) begin automatic logic [63:0] t = '0; for (int i = 0; i < N; i++) t |= {64{gt[o][i]}} & bd[i].d; od[o] <= t; end
  end
endmodule
