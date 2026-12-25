module sub702000090 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); wire act=~rst_n; always_ff @(posedge clk or posedge act) if (act) o<=R; else o<=o+i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t [7:0] m; en_t [7:0] mn; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'hbd; wire [7:0] kk = ~k + 1; wire kn = !kk[1];
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[2]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_comb begin mn = m; cn = cnt; mn[q0].t = cnt[1]; unique case (a[1:0]) 0: for (int i=0;i<3;i++) begin if (&m[p].t[1:0]) continue; mn[i].d = m[a[2:0]].t; end 1,2: mn[a[2:0]].d[5] = m[p].d; default: unique case (a[1:0]) 0: cn[e] = f(b^a); 1,2: mn[a[2:0]].v = m[p^a[2:0]].v; default: mn[a[2:0]] = '{v:a inside {[3:90],8'hf0}, t:b, d:cnt[2]}; endcase endcase end always_ff @(posedge gc) begin m <= mn; cnt <= cn; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 4; end else begin case (st) S0: if (m[a[2:0]].v&&e) st <= S1; S1: st <= st.next(); default: st <= st_t'(1); endcase if (a>b) p <= p-1; if (e) q0 <= q0 + 1; end
sub702000090 #(8,9) u(clk,rst_n,a%(b|1),o3); sub702000090 v(~clk,rst_n,o3,o4);
assign o = m[a[2:0]].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
