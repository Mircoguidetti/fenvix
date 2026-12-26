//C clk=2@0,ck=6@1 rst
module c_iv5 #(parameter W = 1, parameter logic [W-1:0] R = 0) (input wire clk, rst, input wire [W-1:0] d, input wire ci, output reg [W-1:0] q, output wire co); always @(negedge clk) if (rst) q <= R; else {q} <= d ^ {W{ci}}; assign co = &{q, ci}; endmodule
package z_pp7; typedef struct packed {int unsigned w; logic [3:0] k; bit s;} cf_t; localparam int L [4] = '{4, 7, 7, 5}; function automatic int tot(int m); tot = 0; for (int j = 0; j < m; j++) tot += L[j]; endfunction localparam cf_t C = '{w: tot(4), k: 4'(tot(2) * 3), s: 1'b1}; endpackage
module m_pp7 import z_pp7::*; #(parameter cf_t CF = C, parameter int P [4] = L, parameter type T = logic [CF.w-1:0]) (input logic clk, input T d, output T q, output logic [7:0] s); for (genvar g = 0; g < 4; g++) begin : f localparam int B = tot(g); logic [P[g]-1:0] r; always_ff @(posedge clk) r <= d[B +: P[g]] ^ P[g]; if (CF.s) assign q[B +: P[g]] = r; else assign q[$bits(T) - B - 1 -: P[g]] = ~r; end always_comb begin s = 0; foreach (P[j]) s += 8'(P[j]) * q[j]; end endmodule
module z20010(input clk, ck, rst, en, f, input [15:0] a, input signed [7:0] b, input [3:0] c, output [0:0] o_sx2e, output [0:0] o_dd3y, output [0:0] o_dd3x, output [0:0] o_dd3m, output [7:0] o_ds4y, output [3:0] o_ds4n, output [5:0] o_iv5q, output [2:0] o_iv5c, output [32:0] o_as6o, output [1:0] o_as6y, output [2:0] o_as6z, output [0:0] o_as6b, output [22:0] o_pp7q, output [7:0] o_pp7s);
wire cg1c = ~ck;
logic [3:0] cg1r; always_ff @(negedge ck or posedge rst) if (rst) cg1r <= 0; else cg1r <= b[7:6];
typedef struct packed {logic [3:0] a; logic signed [3:0] b; logic [1:0][1:0] c;} sx2t; function automatic sx2t sx2mk(input logic signed [3:0] x, sx2t o); sx2mk = o; sx2mk.b = x * o.b; if (o.b < x) sx2mk.c[o.c[0][0]] = 2'(x); endfunction sx2t sx2p, sx2q; sx2t [1:0] sx2h; always_ff @(negedge ck) begin sx2p <= sx2mk(-(4'(a)), sx2q); if (sx2p == sx2q) sx2q <= {4'($unsigned($unsigned({4'(-6), f}))), 4'(c), 4'((en ? 4'(a) : c))}; else sx2q <= (&a) ? sx2p : sx2mk(-2, sx2h[0]); sx2h <= {sx2h[0], sx2p}; end wire signed [3:0] sx2b = sx2q.b >>> sx2q.c[1][0]; wire [11:0] sx2r = sx2h[1]; wire sx2e = sx2h[0] != sx2h[1] && sx2p.b > sx2q.b;
reg [0:0] dd3p, dd3n, dd3m; wire [0:0] dd3d = ($signed((f ? sx2e : sx2r)) << 2); always @(posedge clk) begin dd3p <= dd3d; dd3m <= dd3p; end always @(negedge clk) dd3n <= ~dd3d; reg dd3t, dd3u; always @(posedge clk) dd3t <= ~dd3u; always @(negedge clk) dd3u <= dd3t ^ (^sx2e); wire [0:0] dd3y = dd3t ? dd3p : dd3n; wire dd3x = dd3t ^ dd3u;
reg [7:0] ds4y; reg [3:0] ds4n; integer ds4k; always @* begin : ds4blk ds4n = 0; ds4y = 8'((8'(sx2r) * b)); begin : ds4in for (ds4k = 0; ds4k < 8; ds4k = ds4k + 1) begin : ds4it if (ds4y[ds4k]) disable ds4it; ds4n = ds4n + 1; end ds4y[0] = sx2e; end if (ds4n == 0) disable ds4blk; ds4y = ds4y + ds4n; end
wire [5:0] iv5q; wire [2:0] iv5c; assign iv5c[0] = (en & !f); wire [5:0] iv5d = $unsigned(dd3y); c_iv5 #(.W(3), .R(0)) u_iv5 [1:0] (.clk(ck), .rst(rst), .d(iv5d), .ci(iv5c[1:0]), .q(iv5q), .co(iv5c[2:1]));
logic signed [-3:29] as6v, as6w; logic [0:3][4:0] as6t; always_ff @(posedge clk or posedge rst) if (rst) as6v <= '0; else begin as6v[(-3 + int'((a * ~($unsigned(ds4y)))) % 32) + 1 -: 2] <= {2'(sx2e), f}; if (en) as6v[16:17] <= as6v[28:29]; if ((en & sx2e)) as6v <= as6v >>> 1; as6t[2'(dd3m)] <= {5'(((en & en) ? (c & 5'sd12) : (iv5c ^ ds4y))), (en && !(8'sd53 > sx2b))}; end
always_comb begin as6w = as6v; as6w[28:29] = as6v[(-3 + int'((a * ~($unsigned(ds4y)))) % 32) + 1 -: 2]; as6w[-3 + int'({4'(b[5:5]), (cg1r > $unsigned(dd3x))}) % 33] ^= (sx2e && (11'(b) == ('0 - '1))); end wire [1:0] as6y = as6w[(-3 + int'((a * ~($unsigned(ds4y)))) % 32) + 1 -: 2]; wire [2:0] as6z = as6t[3][3:1]; wire as6b = as6v[-3] ^ as6t[1][4]; wire [32:0] as6o = as6w;
wire [22:0] pp7q; wire [7:0] pp7s; m_pp7 #(.CF(z_pp7::cf_t'{w: 23, k: 5, s: 0})) u_pp7(.clk(ck), .d({23'((dd3y & cg1r[2:0])), sx2e}), .q(pp7q), .s(pp7s));
assign o_sx2e = sx2e;
assign o_dd3y = dd3y;
assign o_dd3x = dd3x;
assign o_dd3m = dd3m;
assign o_ds4y = ds4y;
assign o_ds4n = ds4n;
assign o_iv5q = iv5q;
assign o_iv5c = iv5c;
assign o_as6o = as6o;
assign o_as6y = as6y;
assign o_as6z = as6z;
assign o_as6b = as6b;
assign o_pp7q = pp7q;
assign o_pp7s = pp7s;
endmodule
