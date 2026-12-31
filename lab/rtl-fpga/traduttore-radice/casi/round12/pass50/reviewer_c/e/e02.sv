// tile with an array of interfaces with clocking of streams, generate if, ready/valid converters of width (gearbox 512 -> 384), keep, last, partial beats
interface axis #(parameter int W = 64) (input logic clk, rst_n); logic v, r, l; logic [W-1:0] d; logic [W/8-1:0] k; modport o (output v, l, d, k, input r, clk, rst_n); modport i (input v, l, d, k, clk, rst_n, output r); endinterface
module gear #(parameter int A = 512, B = 384) (axis.i s, axis.o m); localparam int G = 128, NA = A / G, NB = B / G, D = NA + 2 * NB; logic [D-1:0][G-1:0] b; logic [D-1:0][G/8-1:0] k; logic [$clog2(D+1)-1:0] n; logic l;
  wire pu = s.v & s.r, po = m.v & m.r; wire [$clog2(D+1)-1:0] n1 = po ? (n < NB ? '0 : n - ($clog2(D+1))'(NB)) : n;
  assign s.r = !l && n <= D - NA, m.v = n >= NB || (l && n != 0), m.d = b[NB-1:0], m.k = k[NB-1:0], m.l = l && n <= NB;
  always_ff @(posedge s.clk) begin automatic logic [D-1:0][G-1:0] x = b; automatic logic [D-1:0][G/8-1:0] y = k; if (po) begin x = x >> (NB * G); y = y >> (NB * G / 8); end if (pu) for (int i = 0; i < NA; i++) begin x[n1 + i] = s.d[G*i +: G]; y[n1 + i] = s.k[G/8*i +: G/8]; end
    if (pu | po) b <= x; end
  always_ff @(posedge s.clk or negedge s.rst_n) if (!s.rst_n) begin n <= '0; l <= 0; k <= '0; end else begin automatic logic [D-1:0][G/8-1:0] y = k; if (po) y = y >> (NB * G / 8); if (pu) for (int i = 0; i < NA; i++) y[n1 + i] = s.k[G/8*i +: G/8]; if (pu | po) k <= y; n <= pu ? n1 + ($clog2(D+1))'(NA) : n1; if (pu && s.l) l <= 1; else if (po && m.l) l <= 0; end
endmodule
module e02 #(parameter int N = 2) (input logic clk, rst_n, input logic [N-1:0] v, l, input logic [N-1:0][511:0] d, input logic [N-1:0][63:0] k, output logic [N-1:0] r, ov, ol, input logic [N-1:0] ordy, output logic [N-1:0][383:0] od, output logic [N-1:0][47:0] ok);
  axis #(.W(512)) a [N] (.*); axis #(.W(384)) b [N] (.*);
  for (genvar i = 0; i < N; i++) begin : g assign a[i].v = v[i], a[i].l = l[i], a[i].d = d[i], a[i].k = k[i], r[i] = a[i].r; gear #(512, 384) u (.s(a[i]), .m(b[i])); assign ov[i] = b[i].v, ol[i] = b[i].l, od[i] = b[i].d, ok[i] = b[i].k, b[i].r = ordy[i]; end
endmodule
