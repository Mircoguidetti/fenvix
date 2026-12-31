//C clk=2 rst_n
package pk_ic_ai15; localparam int N = 3, W = 6, D = 6; typedef logic signed [W-1:0] w_t; typedef logic signed [13:0] acc_t; typedef enum logic [1:0] {NOP, ADD, MUL, MAX} op_e;
  typedef struct packed {op_e op; logic v; logic [2*W-1:0] a; logic [2:0] t;} req_t; typedef struct packed {logic v; logic [2:0] t; acc_t [2:0] d;} rsp_t;
  function automatic w_t sat(input acc_t x); if (x > 31) return 31; else if (x < -32) return -32; else return x[W-1:0]; endfunction
  function automatic acc_t rs(input acc_t x, input logic [2:0] s); acc_t t; t = x + (0); return t >>> s; endfunction
  function automatic logic [2:0] cnt(input logic [N-1:0] v); cnt = 0; for (int i = 0; i < N; i++) cnt += v[i]; endfunction
endpackage
module lane_ic_ai15 import pk_ic_ai15::*; #(parameter int ID = 0, parameter bit PIPE = 1) (input logic clk, rst_n, en, input req_t i, input logic [2:0] s, output acc_t o, output logic z);
  acc_t r, n; logic [1:0] cg;
  always_comb begin n = r; unique case (i.op) ADD: n = acc_t'(w_t'(i.a[2*W-1:W])) + w_t'(i.a[W-1:0]); MUL: n = w_t'(i.a[2*W-1:W]) * w_t'(i.a[W-1:0]) + r; MAX: n = w_t'(i.a[2*W-1:W]) > w_t'(i.a[W-1:0]) ? w_t'(i.a[2*W-1:W]) : w_t'(i.a[W-1:0]); default: n = -r; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) r <= '0; else if (en) r <= n;
  if (PIPE) begin : g always_ff @(posedge clk) begin o <= rs(r, s); z <= r == 0; end end else begin : g assign o = rs(r, s); always_comb z = ~|r; end
endmodule
module ic_ai15 import pk_ic_ai15::*; (input logic clk, rst_n, input req_t [2:0] q, input logic [2:0] s, input logic [2:0] ra, input logic [N-1:0] en, input logic bk, output rsp_t p, output logic [2:0][5:0] y, output logic [2:0] c, output logic [N-1:0] g, output w_t mx, output logic full);
  acc_t [2:0] l; logic [N-1:0] z;
  for (genvar k = 0; k < N; k++) begin : ln lane_ic_ai15 #(.ID(k), .PIPE(k % 2)) u(.clk, .rst_n, .en(en[k]), .i(q[(k+1)%N]), .s, .o(l[k]), .z(z[k])); end
  logic [1:0][D-1:0][N-1:0][W-1:0] m; logic b; always_ff @(posedge clk) begin if (q[0].t < D && q[0].v) for (int k = 0; k < N; k++) if (en[k]) m[b][q[0].t][k] <= sat(l[k]); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) b <= 0; else if (bk) b <= ~b;
  wire [2:0] rr = ra < D ? ra : '0;
  always_comb for (int k = 0; k < N; k++) y[k] = m[b][rr][k];
  struct packed {logic [2:0] v; logic [2:0] t;} f [2]; logic [1:0] wp, rp; wire e = wp == rp; assign full = (wp ^ rp) == 2;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp <= '0; rp <= '0; end else begin if (q[0].v && !full) begin f[wp[0:0]] <= '{v: en, t: q[0].t}; wp <= wp + 1'b1; end if (!e && s[0]) rp <= rp + 1'b1; end
  always_comb begin p = '0; p.v = !e; if (!e) begin p.t = f[rp[0:0]].t; for (int k = 0; k < N; k++) p.d[k] = f[rp[0:0]].v[k] ? l[k] : '0; end end
  logic [1:0] last; always_comb begin g = '0; for (int k = 0; k < N; k++) begin automatic int j = (k + last + 1) % N; if (q[j].v) begin g[j] = 1'b1; break; end end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) last <= '0; else for (int k = 0; k < N; k++) if (g[k]) last <= k[1:0];
  assign c = cnt(z | en); always_comb begin mx = sat(l[0]); for (int k = 1; k < N; k++) if (sat(l[k]) < mx) mx = sat(l[k]); end
endmodule
