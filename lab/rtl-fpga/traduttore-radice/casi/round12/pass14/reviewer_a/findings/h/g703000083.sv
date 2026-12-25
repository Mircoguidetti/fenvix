module sub703000083 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); always_ff @(posedge clk or negedge rst_n) if (!rst_n) o<=R; else o<=o+i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t [7:0] m; en_t [7:0] mn; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'hbe; wire [7:0] kk = ~k + 1; wire kn = !kk[1];
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[1]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_ff @(posedge clk) begin if (a>b) begin for (int i=0;i<a[2:0];i++) begin if (a inside {[3:90],8'hf0}) ; m[i].t[i] <= m[p+q0].d; end cnt[e] <= cnt[2]; end else if (kn) begin m[q0-1].d[7:4] <= f(b^a); m[p+q0].v <= m[q0-1].v&&e; end else m[{a[1:0],e}].d[7:4] <= f(a); for (int i=0;i<8;i++) begin if (st==S1) break; m[i].t[i] <= cnt[0]; end m[p^a[2:0]].v <= m[p+q0].v; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 0; end else begin case (st) S0: if (a inside {[3:90],8'hf0}) st <= S1; S1: st <= S2; default: st <= st_t'(3); endcase if (kn) p <= p-1; if (e) q0 <= q0 + 2; end
sub703000083 #(8) u(clk,rst_n,m[p].t,o3); sub703000083 v(clk,rst_n,o3,o4);
assign o = m[q0-1].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
