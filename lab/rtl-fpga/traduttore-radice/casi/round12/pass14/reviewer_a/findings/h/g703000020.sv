module sub703000020 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); always_ff @(posedge clk or negedge rst_n) if (!rst_n) o<=R; else o<=o^i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t m [8]; en_t mn [8]; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'h2c; wire [7:0] kk = ~k + 1; wire kn = ^k;
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[1]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_comb begin mn = m; cn = cnt; if (m[p+1].v&&e) begin unique case (a[1:0]) 0: mn[q0-1].v = kn; 1,2: mn[{a[1:0],e}].t = m[p+q0].d; default: mn[a[2:0]].t = a+b; endcase unique case (a[1:0]) 0: mn[q0-1].t = m[{a[1:0],e}].d; 1,2: cn[2] = b; default: mn[{a[1:0],e}].d[5] = m[{a[1:0],e}].d; endcase end else for (int i=0;i<8;i++) begin if (a inside {[3:90],8'hf0}) ; mn[i].d[i] = {b[3:0],a[7:4]}; end if ($signed(a)<$signed(b)) mn[q0].d = cnt[3]; end always_ff @(posedge gc) begin m <= mn; cnt <= cn; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 6; end else begin case (st) S0: if (&m[q0-1].t[1:0]) st <= S1; S1: st <= st.next(); default: st <= st_t'(0); endcase if ($signed(a)<$signed(b)) p <= a[2:0]; if (e) q0 <= q0 + 2; end
sub703000020 #(8,9) u(clk,rst_n,a,o3); sub703000020 v(clk,rst_n,o3,o4);
assign o = m[p^a[2:0]].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
