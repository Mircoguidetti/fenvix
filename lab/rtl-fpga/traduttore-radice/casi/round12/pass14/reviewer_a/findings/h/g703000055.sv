module sub703000055 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); always_ff @(posedge clk or negedge rst_n) if (!rst_n) o<=R; else o<=o+i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t [7:0] m; en_t [7:0] mn; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'h55; wire [7:0] kk = ~k + 1; wire kn = kk[0];
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[1]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_ff @(posedge clk) begin if (m[a[2:0]].v&&e) begin m[p+q0].d[b[2:0]] <= a%(b|1); m[a[2:0]].d[b[2:0]] <= cnt[1]; end else if (^b) cnt[p[1:0]] <= m[p^a[2:0]].d; unique case (a[1:0]) 0: for (int j=0;j<3;j++) begin if (m[p].v) break; m[j].d[j] <= b; end 1,2: if (kn) begin m[p+1].d <= a^st; m[q0-1].d[3:0] <= kk^a; end else cnt[e] <= k; default: unique case (a[1:0]) 0: cnt[p[1:0]] <= a^st; 1,2: m[p+1] <= '{v:p==q0, t:{b[3:0],a[7:4]}, d:a-b}; default: m[p+q0].v <= kn; endcase endcase m[p+1].d[5] <= f(b^a); end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 3; end else begin case (st) S0: if (a inside {[3:90],8'hf0}) st <= S1; S1: st <= st.next(); default: st <= st_t'(1); endcase if (e) p <= a[2:0]; if (e) q0 <= q0 + 2; end
sub703000055 #(.R(8'hf0)) u(clk,rst_n,f(b^a),o3); sub703000055 v(gc,rst_n,o3,o4);
assign o = m[p+1].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
