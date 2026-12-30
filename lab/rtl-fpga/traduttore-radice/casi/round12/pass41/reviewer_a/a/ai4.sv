interface axis #(parameter W = 16)(input logic clk); logic v, r, l; logic [W-1:0] d; logic [W/8-1:0] k; modport s(input v, l, d, k, output r); modport m(output v, l, d, k, input r); endinterface
module sub_skid #(parameter W = 16)(input logic clk, rst, axis.s i, axis.m o);
  typedef struct packed { logic l; logic [W/8-1:0] k; logic [W-1:0] d; } t; t b0, b1; logic v0, v1;
  assign i.r = !v1; assign o.v = v0; assign {o.l, o.k, o.d} = b0;
  always_ff @(posedge clk) if (rst) {v0, v1} <= '0; else begin
    unique case ({i.v & i.r, o.v & o.r}) 2'b10: if (!v0) begin b0 <= {i.l, i.k, i.d}; v0 <= 1; end else begin b1 <= {i.l, i.k, i.d}; v1 <= 1; end
      2'b01: if (v1) begin b0 <= b1; v1 <= 0; end else v0 <= 0;
      2'b11: if (v1) begin b0 <= b1; b1 <= '{l: i.l, k: i.k, d: i.d}; end else b0 <= '{l: i.l, k: i.k, d: i.d};
      default: ; endcase end
endmodule
module sub_arb #(parameter N = 3)(input logic clk, rst, axis.s i [N], axis.m o, output logic [N-1:0] g);
  logic [N-1:0] rq, last; logic lock; logic [N-1:0] gq; logic [N-1:0][15:0] dd; logic [N-1:0][1:0] kk; logic [N-1:0] ll;
  for (genvar k = 0; k < N; k++) begin : a assign rq[k] = i[k].v; assign dd[k] = i[k].d; assign kk[k] = i[k].k; assign ll[k] = i[k].l; assign i[k].r = g[k] & o.r; end
  logic [2*N-1:0] dbl; always_comb begin dbl = {rq, rq} & ~({rq, rq} - {{N{1'b0}}, last}); g = lock ? gq : dbl[2*N-1:N] | dbl[N-1:0]; end
  always_comb begin o.d = '0; o.k = '0; o.l = 0; for (int k = 0; k < N; k++) if (g[k]) begin o.d |= dd[k]; o.k |= kk[k]; o.l |= ll[k]; end end
  assign o.v = |(g & rq);
  always_ff @(posedge clk) if (rst) begin last <= 1; lock <= 0; gq <= 0; end else if (o.v) begin if (o.r & o.l) begin lock <= 0; last <= {g[N-2:0], g[N-1]}; end else begin lock <= 1; gq <= g; end end
endmodule
module arbt(input logic clk, rst, input logic [2:0] v, l, input logic [2:0][15:0] d, input logic [2:0][1:0] k, output logic [2:0] r, output logic ov, ol, input logic or_, output logic [15:0] od, output logic [1:0] ok, output logic [2:0] g);
  axis #(16) a [3](clk); axis #(16) b [3](clk); axis #(16) c(clk); axis #(16) e(clk);
  for (genvar i = 0; i < 3; i++) begin : q assign a[i].v = v[i]; assign a[i].l = l[i]; assign a[i].d = d[i]; assign a[i].k = k[i]; assign r[i] = a[i].r; sub_skid s(clk, rst, a[i], b[i]); end
  sub_arb #(3) x(clk, rst, b, c, g); sub_skid t(clk, rst, c, e); assign ov = e.v; assign ol = e.l; assign od = e.d; assign ok = e.k; assign e.r = or_;
endmodule
