module sub703000075 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); always_ff @(posedge clk or negedge rst_n) if (!rst_n) o<=R; else o<=o+i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t m [8]; en_t mn [8]; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'hf6; wire [7:0] kk = ~k + 1; wire kn = ^k;
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[1]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_ff @(posedge clk) begin if (p==q0) cnt[a[1:0]] <= cnt[3]; unique case (a[1:0]) 0: m[q0-1] <= '{v:&m[a[2:0]].t[1:0], t:{b[3:0],a[7:4]}, d:b}; 1,2: if (a inside {[3:90],8'hf0}) m[p+1].d <= a-b; default: m[p].d[7:4] <= f(a); endcase m[p] <= '{v:m[q0-1].v, t:f(b^a), d:a%(b|1)}; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 4; end else begin case (st) S0: if ($signed(a)<$signed(b)) st <= S1; S1: st <= st.next(); default: st <= st_t'(0); endcase if (a inside {[3:90],8'hf0}) p <= p-1; if (e) q0 <= q0 + 1; end
sub703000075 #(8,9) u(clk,rst_n,m[p^a[2:0]].d,o3); sub703000075 v(gc,rst_n,o3,o4);
assign o = m[q0].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
