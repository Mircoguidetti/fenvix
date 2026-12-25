module sub702000132 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); wire act=~rst_n; always_ff @(posedge clk or posedge act) if (act) o<=R; else o<=o^i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t m [8]; en_t mn [8]; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'h5d; wire [7:0] kk = ~k + 1; wire kn = ^k;
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[4]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_comb begin mn = m; cn = cnt; mn[q0].v = ^b; unique case (a[1:0]) 0: for (int i=0;i<a[2:0];i++) begin if (kn) ; mn[i].d = m[q0].t; end 1,2: for (int i=0;i<a[2:0];i++) begin if (!e) break; mn[i].t[i] = m[q0].d; end default: mn[p^a[2:0]].v = a>b; endcase end always_ff @(posedge gc) begin m <= mn; cnt <= cn; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 0; end else begin case (st) S0: if (st==S1) st <= S1; S1: st <= st.next(); default: st <= st_t'(3); endcase if (m[p].v) p <= p+1; if (e) q0 <= q0 + 2; end
sub702000132 #(8,9) u(clk,rst_n,a^st,o3); sub702000132 v(gc,rst_n,o3,o4);
assign o = m[p^a[2:0]].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
