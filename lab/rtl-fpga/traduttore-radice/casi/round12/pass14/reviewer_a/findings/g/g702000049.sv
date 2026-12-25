module sub702000049 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); wire act=~rst_n; always_ff @(posedge clk or posedge act) if (act) o<=R; else o<=o-i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t m [8]; en_t mn [8]; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'hbe; wire [7:0] kk = ~k + 1; wire kn = ^k;
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[5]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_comb begin mn = m; cn = cnt; mn[p].v = ^b; unique case (a[1:0]) 0: unique case (a[1:0]) 0: cn[p[1:0]] = $signed(a)>>>b[2:0]; 1,2: mn[p+1] = '{v:&m[q0-1].t[1:0], t:$signed(a)>>>b[2:0], d:a%(b|1)}; default: mn[q0-1] = '{v:^b, t:k, d:a+b}; endcase 1,2: if (a>b) cn[e] = $signed(a)>>>b[2:0]; default: mn[p] = '{v:^b, t:a%(b|1), d:a^st}; endcase end always_ff @(posedge clk) begin m <= mn; cnt <= cn; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 7; end else begin case (st) S0: if (m[{a[1:0],e}].v&&e) st <= S1; S1: st <= S2; default: st <= st_t'(3); endcase if (m[p+q0].v&&e) p <= p-1; if (e) q0 <= q0 + 1; end
sub702000049 #(.R(8'hf0)) u(clk,rst_n,a,o3); sub702000049 v(clk,rst_n,o3,o4);
assign o = m[p^a[2:0]].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
