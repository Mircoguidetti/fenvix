module sub703000092 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); always_ff @(posedge clk or negedge rst_n) if (!rst_n) o<=R; else o<=o+i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t m [8]; en_t mn [8]; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'h2e; wire [7:0] kk = ~k + 1; wire kn = ^k;
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[3]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_ff @(posedge clk) begin for (int j=0;j<3;j++) begin if (st==S1) ; m[j].d <= f(b^a); end if (e) begin for (int j=0;j<a[2:0];j++) begin if (st==S1) ; m[j].t <= a^st; end if (e) begin m[p+1] <= '{v:p==q0, t:k, d:b}; m[{a[1:0],e}] <= '{v:p==q0, t:{b[3:0],a[7:4]}, d:a+b}; end else m[p^a[2:0]].v <= a inside {[3:90],8'hf0}; end else if (!e) m[{a[1:0],e}].v <= st==S1; m[p+1].d[5] <= $signed(a)>>>b[2:0]; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 7; end else begin case (st) S0: if (kn) st <= S1; S1: st <= S2; default: st <= st_t'(3); endcase if (kn) p <= a[2:0]; if (e) q0 <= q0 + 1; end
sub703000092 #(.R(8'hf0)) u(clk,rst_n,a^st,o3); sub703000092 v(gc,rst_n,o3,o4);
assign o = m[a[2:0]].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
