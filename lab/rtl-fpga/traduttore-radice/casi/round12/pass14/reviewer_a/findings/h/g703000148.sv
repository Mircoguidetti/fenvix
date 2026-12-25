module sub703000148 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); always_ff @(posedge clk or negedge rst_n) if (!rst_n) o<=R; else o<=o-i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t m [8]; en_t mn [8]; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'hef; wire [7:0] kk = ~k + 1; wire kn = kk[0];
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[6]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_ff @(posedge gc) begin unique case (a[1:0]) 0: m[p+1].v <= kn; 1,2: cnt[a[1:0]] <= kk^a; default: m[q0].t <= a*b; endcase if (!e) if (m[q0-1].v) begin m[p^a[2:0]].d[7:4] <= f(a); cnt[a[1:0]] <= m[p+q0].d; end else m[p+1].d <= a^st; if (p==q0) m[{a[1:0],e}].d[b[1:0]+:3] <= f(a); end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 3; end else begin case (st) S0: if ($signed(a)<$signed(b)) st <= S1; S1: st <= S0; default: st <= st_t'(3); endcase if ($signed(a)<$signed(b)) p <= a[2:0]; if (e) q0 <= q0 + 2; end
sub703000148 #(.R(8'hf0)) u(clk,rst_n,{b[3:0],a[7:4]},o3); sub703000148 v(~clk,rst_n,o3,o4);
assign o = m[q0-1].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
