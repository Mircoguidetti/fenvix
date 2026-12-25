module sub703000081 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); always_ff @(posedge clk or negedge rst_n) if (!rst_n) o<=R; else o<=o^i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t [7:0] m; en_t [7:0] mn; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'h22; wire [7:0] kk = ~k + 1; wire kn = !kk[1];
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[1]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_ff @(posedge gc) begin m[p+1].d[b[1:0]+:3] <= b; if (e) begin if (^b) m[p^a[2:0]].t <= m[p+1].t; unique case (a[1:0]) 0: m[p^a[2:0]].d <= a; 1,2: m[q0] <= '{v:!e, t:f(a), d:k}; default: m[p+q0].v <= a>b; endcase end else m[p+1].d <= cnt[2]; if (m[p].v&&e) m[p+q0].d[b[2:0]] <= a-b; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 5; end else begin case (st) S0: if (m[p+1].v) st <= S1; S1: st <= st.next(); default: st <= st_t'(3); endcase if (m[q0-1].v) p <= p+1; if (e) q0 <= q0 + 1; end
sub703000081 #(.R(8'hf0)) u(clk,rst_n,m[p+1].t,o3); sub703000081 v(~clk,rst_n,o3,o4);
assign o = m[p+1].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
