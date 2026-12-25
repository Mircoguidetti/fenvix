module sub703000043 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); always_ff @(posedge clk or negedge rst_n) if (!rst_n) o<=R; else o<=o-i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t [7:0] m; en_t [7:0] mn; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'h75; wire [7:0] kk = ~k + 1; wire kn = !kk[1];
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[6]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_comb begin mn = m; cn = cnt; for (int i=0;i<a[2:0];i++) begin if (kn) ; mn[i].t[i] = a+b; end unique case (a[1:0]) 0: if (!e) mn[p+1].d = k; 1,2: mn[a[2:0]].v = st==S1; default: for (int j=0;j<a[2:0];j++) begin if ($signed(a)<$signed(b)) break; mn[j].t = m[q0].d; end endcase end always_ff @(posedge clk) begin m <= mn; cnt <= cn; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 2; end else begin case (st) S0: if (m[{a[1:0],e}].v) st <= S1; S1: st <= S2; default: st <= st_t'(0); endcase if (m[p^a[2:0]].v) p <= a[2:0]; if (e) q0 <= q0 + 2; end
sub703000043 #(.R(8'hf0)) u(clk,rst_n,a%(b|1),o3); sub703000043 v(gc,rst_n,o3,o4);
assign o = m[q0].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
