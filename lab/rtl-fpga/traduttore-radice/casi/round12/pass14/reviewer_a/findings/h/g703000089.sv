module sub703000089 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); always_ff @(posedge clk or negedge rst_n) if (!rst_n) o<=R; else o<=o^i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t m [8]; en_t mn [8]; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'hfb; wire [7:0] kk = ~k + 1; wire kn = ^k;
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[3]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_ff @(posedge clk) begin if (m[p+1].v) begin if (kn) begin m[p^a[2:0]] <= '{v:a>b, t:$signed(a)>>>b[2:0], d:m[p^a[2:0]].t}; m[p].d[5] <= f(a); end else m[a[2:0]].d[7:4] <= a-b; unique case (a[1:0]) 0: m[p+1] <= '{v:st==S1, t:m[p+1].d, d:k}; 1,2: m[p^a[2:0]] <= '{v:&m[p^a[2:0]].t[1:0], t:cnt[2], d:{b[3:0],a[7:4]}}; default: cnt[2] <= b; endcase end else if (p==q0) begin m[q0-1].v <= e; cnt[2] <= cnt[3]; end else m[q0-1].t <= a*b; cnt[e] <= kk^a; m[p+1].v <= m[q0].v; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 2; end else begin case (st) S0: if (p==q0) st <= S1; S1: st <= st.next(); default: st <= st_t'(0); endcase if (&m[p+1].t[1:0]) p <= p+1; if (e) q0 <= q0 + 1; end
sub703000089 #(8,9) u(clk,rst_n,cnt[3],o3); sub703000089 v(clk,rst_n,o3,o4);
assign o = m[q0-1].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
