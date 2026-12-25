module sub702000066 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); wire act=~rst_n; always_ff @(posedge clk or posedge act) if (act) o<=R; else o<=o+i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t m [8]; en_t mn [8]; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'hae; wire [7:0] kk = ~k + 1; wire kn = kk[0];
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[4]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_ff @(posedge gc) begin if (!e) unique case (a[1:0]) 0: m[q0-1] <= '{v:m[{a[1:0],e}].v&&e, t:a*b, d:a+b}; 1,2: m[a[2:0]] <= '{v:a>b, t:a*b, d:a%(b|1)}; default: m[{a[1:0],e}].v <= &m[q0-1].t[1:0]; endcase unique case (a[1:0]) 0: m[p+1].d <= $signed(a)>>>b[2:0]; 1,2: if (st==S1) begin m[q0-1] <= '{v:a inside {[3:90],8'hf0}, t:{b[3:0],a[7:4]}, d:a+b}; m[{a[1:0],e}] <= '{v:^b, t:a-b, d:f(b^a)}; end else cnt[p[1:0]] <= cnt[1]; default: m[p+q0].v <= !e; endcase if (st==S1) m[p+1].t <= f(a); end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 2; end else begin case (st) S0: if (kn) st <= S1; S1: st <= S2; default: st <= st_t'(3); endcase if (p==q0) p <= a[2:0]; if (e) q0 <= q0 + b[1:0]; end
sub702000066 #(8) u(clk,rst_n,m[q0-1].d,o3); sub702000066 v(gc,rst_n,o3,o4);
assign o = m[{a[1:0],e}].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
