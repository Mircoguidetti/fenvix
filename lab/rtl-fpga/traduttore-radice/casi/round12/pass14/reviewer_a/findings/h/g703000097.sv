module sub703000097 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); always_ff @(posedge clk or negedge rst_n) if (!rst_n) o<=R; else o<=o^i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t m [8]; en_t mn [8]; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'h16; wire [7:0] kk = ~k + 1; wire kn = ^k;
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[4]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_comb begin mn = m; cn = cnt; if (^b) begin cn[a[1:0]] = m[p^a[2:0]].t; if (&m[p^a[2:0]].t[1:0]) mn[p^a[2:0]].d[3:0] = cnt[2]; end else if (kn) begin cn[p[1:0]] = f(a); mn[q0-1].v = p==q0; end else mn[p].t = m[{a[1:0],e}].d; if (&m[p].t[1:0]) begin for (int i=0;i<a[2:0];i++) begin if (a inside {[3:90],8'hf0}) ; mn[i].d = b; end if (st==S1) begin mn[p^a[2:0]].v = &m[{a[1:0],e}].t[1:0]; cn[e] = m[{a[1:0],e}].d; end else mn[p^a[2:0]].v = ^b; end else if (a>b) begin mn[p+1].t = k; mn[p+1] = '{v:^b, t:a-b, d:a*b}; end else mn[q0-1].d[5] = kk^a; end always_ff @(posedge clk) begin m <= mn; cnt <= cn; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 3; end else begin case (st) S0: if (a inside {[3:90],8'hf0}) st <= S1; S1: st <= st.next(); default: st <= st_t'(3); endcase if ($signed(a)<$signed(b)) p <= p+1; if (e) q0 <= q0 + b[1:0]; end
sub703000097 #(.R(8'hf0)) u(clk,rst_n,a,o3); sub703000097 v(gc,rst_n,o3,o4);
assign o = m[q0].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
