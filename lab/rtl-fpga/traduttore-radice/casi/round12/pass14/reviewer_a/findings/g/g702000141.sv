module sub702000141 #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); wire act=~rst_n; always_ff @(posedge clk or posedge act) if (act) o<=R; else o<=o+i; endmodule
module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);
typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;
en_t [7:0] m; en_t [7:0] mn; logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'hf6; wire [7:0] kk = ~k + 1; wire kn = ^k;
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[2]}; return y; endfunction
logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;
always_ff @(posedge gc) begin m[a[2:0]].v <= &m[q0].t[1:0]; m[q0-1] <= '{v:^b, t:f(b^a), d:m[p^a[2:0]].t}; unique case (a[1:0]) 0: m[p+q0].v <= ^b; 1,2: cnt[2] <= a+b; default: m[p] <= '{v:st==S1, t:f(a), d:k}; endcase end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= 4; end else begin case (st) S0: if (m[a[2:0]].v&&e) st <= S1; S1: st <= st.next(); default: st <= st_t'(0); endcase if ($signed(a)<$signed(b)) p <= p+1; if (e) q0 <= q0 + 2; end
sub702000141 #(8,9) u(clk,rst_n,f(b^a),o3); sub702000141 v(clk,rst_n,o3,o4);
assign o = m[q0].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule
