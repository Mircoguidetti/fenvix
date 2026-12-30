module fpadd #(parameter E=8, M=23) (input logic clk, input logic vld, input logic [E+M:0] a, b, output logic [E+M:0] z, output logic ovld);
  typedef struct packed {logic s; logic [E-1:0] e; logic [M-1:0] m;} fp_t; fp_t x, y; logic [M+4:0] ma, mb, sh; logic signed [M+5:0] sum; logic [E:0] ex; logic st; logic [$clog2(M+5):0] lz; logic [E-1:0] d;
  fp_t r; logic v1; logic [M+5:0] mag; logic sg; logic [E:0] e1; logic [M+4:0] n;
  always_comb begin
    {x, y} = a[E+M-1:0] >= b[E+M-1:0] ? {a, b} : {b, a}; d = x.e - y.e; ma = {1'b0, |x.e, x.m, 3'b0}; mb = {1'b0, |y.e, y.m, 3'b0};
    sh = d > M+4 ? '0 : mb >> d; st = 0; for (int i = 0; i < M+5; i++) st |= (i < d) & mb[i]; sh[0] |= st;
  end
  always_ff @(posedge clk) begin v1 <= vld; mag <= x.s == y.s ? ma + sh : ma - sh; sg <= x.s; e1 <= x.e; end
  always_comb begin lz = 0; for (int i = M+4; i >= 0; i--) begin if (mag[i]) break; lz++; end n = mag << lz; r = '0;
    if (mag != 0) begin automatic logic signed [E+1:0] e = $signed({1'b0, e1}) + 1 - $signed({1'b0, lz}); automatic logic up = n[3] & (|n[2:0] | n[4]); automatic logic [M+1:0] q = {1'b0, n[M+4:4]} + up; if (q[M+1]) e++; r.s = sg; if (e <= 0) r = {sg, {(E+M){1'b0}}}; else if (e >= (1<<E)-1) begin r.e = '1; r.m = 0; end else begin r.e = e[E-1:0]; r.m = q[M+1] ? q[M:1] : q[M-1:0]; end end end
  always_ff @(posedge clk) {z, ovld} <= {r, v1};
endmodule
