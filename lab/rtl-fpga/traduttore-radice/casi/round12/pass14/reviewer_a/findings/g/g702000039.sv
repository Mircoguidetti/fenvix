module sub702000039 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); wire act=~rst_n; always_ff @(posedge clk or posedge act) if (act) o<=R; else o<=o^i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t m [8]; en_t mn [8]; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'h6f; wire [7:0] kk = ~k + 1; wire kn = ^k;
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[1]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_ff @(posedge clk) begin if (m[q0].v&&e) begin m[q0-1].d <= a-b; m[q0-1].d <= a+b; end else if (m[q0].v) m[p^a[2:0]].d[b[2:0]] <= k; if (!e) begin unique case (a[1:0]) 0: m[a[2:0]] <= '{v:m[q0-1].v&&e, t:$signed(a)>>>b[2:0], d:b}; 1,2: m[a[2:0]].t <= m[p].t; default: m[p].v <= $signed(a)<$signed(b); endcase m[p+1].d[3:0] <= a; end else m[p].v <= kn; cnt[p[1:0]] <= a+b; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 3; end else begin case (st) S0: if (kn) st <= S1; S1: st <= S2; default: st <= st_t'(1); endcase if (m[p+1].v&&e) p <= a[2:0]; if (e) q0 <= q0 + 1; end
sub702000039 #(8,9) u(clk,rst_n,kk^a,o3); sub702000039 v(clk,rst_n,o3,o4);
assign o = m[q0-1].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
