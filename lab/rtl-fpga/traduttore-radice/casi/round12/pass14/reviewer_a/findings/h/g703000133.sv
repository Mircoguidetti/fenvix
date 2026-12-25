module sub703000133 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); always_ff @(posedge clk or negedge rst_n) if (!rst_n) o<=R; else o<=o^i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t [7:0] m; en_t [7:0] mn; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'h32; wire [7:0] kk = ~k + 1; wire kn = kk[0];
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[2]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_comb begin mn = m; cn = cnt; if (^b) begin mn[q0-1].d[7:4] = a*b; mn[p+q0] = '{v:$signed(a)<$signed(b), t:m[p+q0].t, d:a+b}; end else if (e) begin mn[q0-1] = '{v:m[a[2:0]].v&&e, t:a-b, d:a^st}; mn[p+q0] = '{v:st==S1, t:{b[3:0],a[7:4]}, d:a%(b|1)}; end else mn[q0].d = f(a); for (int i=0;i<8;i++) begin if (kn) break; mn[i].d = a*b; end end always_ff @(posedge clk) begin m <= mn; cnt <= cn; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 4; end else begin case (st) S0: if (&m[a[2:0]].t[1:0]) st <= S1; S1: st <= st.next(); default: st <= st_t'(1); endcase if (a>b) p <= p+1; if (e) q0 <= q0 + 2; end
sub703000133 #(8,9) u(clk,rst_n,a,o3); sub703000133 v(~clk,rst_n,o3,o4);
assign o = m[p].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
