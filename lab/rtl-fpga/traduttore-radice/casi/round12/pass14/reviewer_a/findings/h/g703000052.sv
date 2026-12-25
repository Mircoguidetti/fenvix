module sub703000052 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); always_ff @(posedge clk or negedge rst_n) if (!rst_n) o<=R; else o<=o-i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t [7:0] m; en_t [7:0] mn; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'hb5; wire [7:0] kk = ~k + 1; wire kn = kk[0];
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[5]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_comb begin mn = m; cn = cnt; for (int i=0;i<8;i++) begin if ($signed(a)<$signed(b)) ; mn[i].d = m[p+1].d; end unique case (a[1:0]) 0: for (int j=0;j<3;j++) begin if (a inside {[3:90],8'hf0}) break; mn[j].t[j] = a%(b|1); end 1,2: mn[a[2:0]] = '{v:&m[p+q0].t[1:0], t:$signed(a)>>>b[2:0], d:a}; default: if (m[p^a[2:0]].v) begin mn[p+1].v = e; mn[p^a[2:0]] = '{v:$signed(a)<$signed(b), t:a*b, d:kk^a}; end else cn[e] = m[p].t; endcase end always_ff @(posedge gc) begin m <= mn; cnt <= cn; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 2; end else begin case (st) S0: if (kn) st <= S1; S1: st <= S0; default: st <= st_t'(1); endcase if ($signed(a)<$signed(b)) p <= p+1; if (e) q0 <= q0 + 2; end
sub703000052 #(.R(8'hf0)) u(clk,rst_n,a-b,o3); sub703000052 v(~clk,rst_n,o3,o4);
assign o = m[q0-1].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
