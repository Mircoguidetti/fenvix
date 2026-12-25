module sub702000015 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); wire act=~rst_n; always_ff @(posedge clk or posedge act) if (act) o<=R; else o<=o+i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t m [8]; en_t mn [8]; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'h3f; wire [7:0] kk = ~k + 1; wire kn = ^k;
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[6]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_comb begin mn = m; cn = cnt; cn[2] = m[{a[1:0],e}].t; unique case (a[1:0]) 0: if (a>b) begin cn[a[1:0]] = kk^a; mn[p^a[2:0]].v = $signed(a)<$signed(b); end else mn[q0-1] = '{v:a>b, t:a^st, d:b}; 1,2: unique case (a[1:0]) 0: mn[p+1].t = a+b; 1,2: mn[q0] = '{v:e, t:f(a), d:a^st}; default: mn[q0].t = {b[3:0],a[7:4]}; endcase default: mn[a[2:0]].d[3:0] = a+b; endcase end always_ff @(posedge gc) begin m <= mn; cnt <= cn; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 6; end else begin case (st) S0: if (a inside {[3:90],8'hf0}) st <= S1; S1: st <= st.next(); default: st <= st_t'(3); endcase if (!e) p <= a[2:0]; if (e) q0 <= q0 + 1; end
sub702000015 #(.R(8'hf0)) u(clk,rst_n,f(b^a),o3); sub702000015 v(~clk,rst_n,o3,o4);
assign o = m[{a[1:0],e}].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
