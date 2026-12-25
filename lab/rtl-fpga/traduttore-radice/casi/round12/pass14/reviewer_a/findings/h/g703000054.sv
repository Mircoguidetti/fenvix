module sub703000054 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); always_ff @(posedge clk or negedge rst_n) if (!rst_n) o<=R; else o<=o+i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t m [8]; en_t mn [8]; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'h5f; wire [7:0] kk = ~k + 1; wire kn = !kk[1];
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[4]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_ff @(posedge clk) begin unique case (a[1:0]) 0: m[{a[1:0],e}].d[b[1:0]+:3] <= a*b; 1,2: cnt[2] <= {b[3:0],a[7:4]}; default: m[p+q0] <= '{v:e, t:f(a), d:$signed(a)>>>b[2:0]}; endcase m[p^a[2:0]].t <= k; for (int j=0;j<8;j++) begin if (kn) continue; m[j].t <= m[{a[1:0],e}].d; end end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 6; end else begin case (st) S0: if (!e) st <= S1; S1: st <= S0; default: st <= st_t'(0); endcase if (st==S1) p <= p+1; if (e) q0 <= q0 + b[1:0]; end
sub703000054 #(8) u(clk,rst_n,a%(b|1),o3); sub703000054 v(gc,rst_n,o3,o4);
assign o = m[{a[1:0],e}].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
