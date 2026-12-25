module sub702000146 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); wire act=~rst_n; always_ff @(posedge clk or posedge act) if (act) o<=R; else o<=o^i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t [7:0] m; en_t [7:0] mn; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'hdf; wire [7:0] kk = ~k + 1; wire kn = ^k;
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[1]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_ff @(posedge clk) begin unique case (a[1:0]) 0: for (int i=0;i<a[2:0];i++) begin if ($signed(a)<$signed(b)) ; m[i].t[i] <= a%(b|1); end 1,2: m[p^a[2:0]].t <= {b[3:0],a[7:4]}; default: unique case (a[1:0]) 0: m[p+1] <= '{v:e, t:f(a), d:{b[3:0],a[7:4]}}; 1,2: m[a[2:0]].d[3:0] <= kk^a; default: cnt[e] <= a%(b|1); endcase endcase if (a inside {[3:90],8'hf0}) begin if ($signed(a)<$signed(b)) m[q0-1].d[b[2:0]] <= m[{a[1:0],e}].t; cnt[2] <= a+b; end else m[q0].v <= p==q0; if (e) begin m[q0-1] <= '{v:e, t:f(a), d:m[p+q0].t}; m[p+1].t <= a; end else m[p+q0].v <= e; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 5; end else begin case (st) S0: if (&m[p+1].t[1:0]) st <= S1; S1: st <= S0; default: st <= st_t'(1); endcase if (!e) p <= p-1; if (e) q0 <= q0 + 2; end
sub702000146 #(.R(8'hf0)) u(clk,rst_n,{b[3:0],a[7:4]},o3); sub702000146 v(clk,rst_n,o3,o4);
assign o = m[{a[1:0],e}].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
