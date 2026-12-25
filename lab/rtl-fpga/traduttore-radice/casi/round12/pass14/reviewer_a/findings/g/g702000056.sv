module sub702000056 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); wire act=~rst_n; always_ff @(posedge clk or posedge act) if (act) o<=R; else o<=o+i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t m [8]; en_t mn [8]; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'h2; wire [7:0] kk = ~k + 1; wire kn = kk[0];
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[3]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_ff @(posedge gc) begin unique case (a[1:0]) 0: if (m[p+q0].v) m[q0-1].v <= &m[p^a[2:0]].t[1:0]; 1,2: cnt[p[1:0]] <= m[q0].t; default: if (^b) m[q0].d <= f(b^a); endcase unique case (a[1:0]) 0: if (a>b) begin m[p+1].d <= f(a); m[q0-1].v <= a>b; end else m[q0-1].d[b[1:0]+:3] <= f(b^a); 1,2: m[p+q0].d[3:0] <= {b[3:0],a[7:4]}; default: if (st==S1) begin m[p+1] <= '{v:p==q0, t:a-b, d:b}; m[q0].d[b[1:0]+:3] <= m[p+q0].t; end else m[q0].d[b[2:0]] <= k; endcase m[{a[1:0],e}].v <= a>b; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 3; end else begin case (st) S0: if (a>b) st <= S1; S1: st <= st.next(); default: st <= st_t'(0); endcase if (^b) p <= p-1; if (e) q0 <= q0 + 2; end
sub702000056 #(8,9) u(clk,rst_n,a+b,o3); sub702000056 v(clk,rst_n,o3,o4);
assign o = m[{a[1:0],e}].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
