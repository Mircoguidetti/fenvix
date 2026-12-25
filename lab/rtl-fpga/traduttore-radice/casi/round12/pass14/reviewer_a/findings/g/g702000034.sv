module sub702000034 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); wire act=~rst_n; always_ff @(posedge clk or posedge act) if (act) o<=R; else o<=o^i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t [7:0] m; en_t [7:0] mn; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'hb7; wire [7:0] kk = ~k + 1; wire kn = kk[0];
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[6]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_ff @(posedge clk) begin cnt[a[1:0]] <= k; unique case (a[1:0]) 0: for (int i=0;i<3;i++) begin if (m[p+1].v&&e) ; m[i].t[i] <= {b[3:0],a[7:4]}; end 1,2: for (int j=0;j<a[2:0];j++) begin if (a>b) break; m[j].d <= m[a[2:0]].t; end default: m[{a[1:0],e}].d[b[2:0]] <= cnt[0]; endcase m[a[2:0]].v <= m[p+1].v&&e; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 3; end else begin case (st) S0: if (&m[p+q0].t[1:0]) st <= S1; S1: st <= st.next(); default: st <= st_t'(1); endcase if (st==S1) p <= a[2:0]; if (e) q0 <= q0 + 1; end
sub702000034 #(8,9) u(clk,rst_n,cnt[0],o3); sub702000034 v(clk,rst_n,o3,o4);
assign o = m[p+q0].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
