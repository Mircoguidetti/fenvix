module sub703000123 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); always_ff @(posedge clk or negedge rst_n) if (!rst_n) o<=R; else o<=o+i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t [7:0] m; en_t [7:0] mn; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'hd7; wire [7:0] kk = ~k + 1; wire kn = kk[0];
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[3]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_ff @(posedge clk) begin if (a>b) begin if ($signed(a)<$signed(b)) m[p+1] <= '{v:st==S1, t:{b[3:0],a[7:4]}, d:kk^a}; m[p].v <= m[q0].v&&e; end else m[q0].d[5] <= m[a[2:0]].t; unique case (a[1:0]) 0: unique case (a[1:0]) 0: m[p].d[7:4] <= a+b; 1,2: cnt[p[1:0]] <= a%(b|1); default: m[q0-1].d[b[1:0]+:3] <= $signed(a)>>>b[2:0]; endcase 1,2: if (e) m[{a[1:0],e}].t <= f(a); default: for (int i=0;i<3;i++) begin if (p==q0) break; m[i].d[i] <= kk^a; end endcase if (st==S1) begin m[p^a[2:0]].d <= k; m[p] <= '{v:st==S1, t:a%(b|1), d:f(a)}; end else m[p] <= '{v:st==S1, t:a%(b|1), d:a*b}; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 4; end else begin case (st) S0: if (&m[p+1].t[1:0]) st <= S1; S1: st <= S2; default: st <= st_t'(3); endcase if (p==q0) p <= a[2:0]; if (e) q0 <= q0 + 1; end
sub703000123 #(8) u(clk,rst_n,a*b,o3); sub703000123 v(gc,rst_n,o3,o4);
assign o = m[p^a[2:0]].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
