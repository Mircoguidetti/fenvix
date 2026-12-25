module sub702000142 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); wire act=~rst_n; always_ff @(posedge clk or posedge act) if (act) o<=R; else o<=o-i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t [7:0] m; en_t [7:0] mn; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'hfc; wire [7:0] kk = ~k + 1; wire kn = kk[0];
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[5]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_comb begin mn = m; cn = cnt; mn[q0-1].v = st==S1; if (e) begin mn[p+1].d[b[1:0]+:3] = a-b; if (a inside {[3:90],8'hf0}) begin mn[p].t = m[p+q0].t; mn[p+1] = '{v:e, t:f(b^a), d:cnt[1]}; end else cn[a[1:0]] = $signed(a)>>>b[2:0]; end else unique case (a[1:0]) 0: cn[2] = b; 1,2: cn[a[1:0]] = f(b^a); default: mn[p+q0].d[b[2:0]] = cnt[0]; endcase end always_ff @(posedge clk) begin m <= mn; cnt <= cn; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 2; end else begin case (st) S0: if (st==S1) st <= S1; S1: st <= S0; default: st <= st_t'(0); endcase if (&m[q0].t[1:0]) p <= a[2:0]; if (e) q0 <= q0 + 2; end
sub702000142 #(8) u(clk,rst_n,a,o3); sub702000142 v(gc,rst_n,o3,o4);
assign o = m[p^a[2:0]].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
