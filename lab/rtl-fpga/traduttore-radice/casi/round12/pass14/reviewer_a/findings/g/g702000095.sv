module sub702000095 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); wire act=~rst_n; always_ff @(posedge clk or posedge act) if (act) o<=R; else o<=o+i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t [7:0] m; en_t [7:0] mn; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'he3; wire [7:0] kk = ~k + 1; wire kn = kk[0];
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[2]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_ff @(posedge gc) begin unique case (a[1:0]) 0: unique case (a[1:0]) 0: m[{a[1:0],e}].d[7:4] <= kk^a; 1,2: m[p+q0].v <= m[q0].v; default: cnt[e] <= m[{a[1:0],e}].t; endcase 1,2: m[p+1] <= '{v:m[a[2:0]].v&&e, t:f(a), d:m[a[2:0]].d}; default: m[p+1].d[b[1:0]+:3] <= a-b; endcase unique case (a[1:0]) 0: if (^b) m[q0].v <= st==S1; 1,2: unique case (a[1:0]) 0: cnt[p[1:0]] <= $signed(a)>>>b[2:0]; 1,2: m[a[2:0]].v <= m[p].v; default: m[p+q0].v <= p==q0; endcase default: m[q0].t <= a+b; endcase unique case (a[1:0]) 0: cnt[p[1:0]] <= cnt[2]; 1,2: m[p+1].v <= st==S1; default: m[p+q0] <= '{v:st==S1, t:{b[3:0],a[7:4]}, d:f(a)}; endcase end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 0; end else begin case (st) S0: if (kn) st <= S1; S1: st <= S2; default: st <= st_t'(0); endcase if (st==S1) p <= p-1; if (e) q0 <= q0 + 2; end
sub702000095 #(8) u(clk,rst_n,b,o3); sub702000095 v(gc,rst_n,o3,o4);
assign o = m[p].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
