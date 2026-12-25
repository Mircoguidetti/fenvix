module sub702000051 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); wire act=~rst_n; always_ff @(posedge clk or posedge act) if (act) o<=R; else o<=o+i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t m [8]; en_t mn [8]; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'h28; wire [7:0] kk = ~k + 1; wire kn = !kk[1];
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[3]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_comb begin mn = m; cn = cnt; if (^b) for (int j=0;j<8;j++) begin if (p==q0) ; mn[j].d[j] = a+b; end unique case (a[1:0]) 0: mn[p^a[2:0]].v = ^b; 1,2: if (&m[p].t[1:0]) begin mn[q0-1].d[5] = m[{a[1:0],e}].t; mn[q0-1].d = $signed(a)>>>b[2:0]; end else mn[p].d[3:0] = $signed(a)>>>b[2:0]; default: unique case (a[1:0]) 0: mn[p+1].d = cnt[2]; 1,2: mn[a[2:0]].d = b; default: cn[p[1:0]] = a*b; endcase endcase end always_ff @(posedge gc) begin m <= mn; cnt <= cn; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 4; end else begin case (st) S0: if (e) st <= S1; S1: st <= S0; default: st <= st_t'(1); endcase if (&m[p].t[1:0]) p <= a[2:0]; if (e) q0 <= q0 + 1; end
sub702000051 #(.R(8'hf0)) u(clk,rst_n,a*b,o3); sub702000051 v(clk,rst_n,o3,o4);
assign o = m[p^a[2:0]].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
