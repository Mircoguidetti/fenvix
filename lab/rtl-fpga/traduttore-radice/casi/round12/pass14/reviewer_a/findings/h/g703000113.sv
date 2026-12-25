module sub703000113 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); always_ff @(posedge clk or negedge rst_n) if (!rst_n) o<=R; else o<=o-i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t m [8]; en_t mn [8]; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'hf9; wire [7:0] kk = ~k + 1; wire kn = ^k;
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[1]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_ff @(posedge clk) begin if (m[{a[1:0],e}].v&&e) begin if (a inside {[3:90],8'hf0}) begin m[p].v <= kn; m[q0] <= '{v:st==S1, t:a^st, d:$signed(a)>>>b[2:0]}; end else m[q0] <= '{v:a>b, t:a*b, d:$signed(a)>>>b[2:0]}; m[p].d[7:4] <= a*b; end else m[p+q0].v <= $signed(a)<$signed(b); m[p^a[2:0]] <= '{v:!e, t:{b[3:0],a[7:4]}, d:k}; unique case (a[1:0]) 0: m[p^a[2:0]].t <= a%(b|1); 1,2: m[p^a[2:0]].d[b[1:0]+:3] <= a+b; default: m[p+1].t <= k; endcase end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 7; end else begin case (st) S0: if (st==S1) st <= S1; S1: st <= S0; default: st <= st_t'(1); endcase if (kn) p <= p-1; if (e) q0 <= q0 + b[1:0]; end
sub703000113 #(.R(8'hf0)) u(clk,rst_n,a+b,o3); sub703000113 v(clk,rst_n,o3,o4);
assign o = m[q0].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
