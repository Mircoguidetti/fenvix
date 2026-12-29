//C clk=2@0 rst
module c_iv2 #(parameter W = 1, parameter logic [W-1:0] R = 0) (input wire clk, rst, input wire [W-1:0] d, input wire ci, output reg [W-1:0] q, output wire co); always @(posedge clk or posedge rst) if (rst) q <= R; else {q} <= d ^ {W{ci}}; assign co = &{q, ci}; endmodule
package z_pp7; typedef struct packed {int unsigned w; logic [3:0] k; bit s;} cf_t; localparam int L [4] = '{8, 6, 1, 6}; function automatic int tot(int m); tot = 0; for (int j = 0; j < m; j++) tot += L[j]; endfunction localparam cf_t C = '{w: tot(4), k: 4'(tot(2) * 3), s: 1'b1}; endpackage
module m_pp7 import z_pp7::*; #(parameter cf_t CF = C, parameter int P [4] = L, parameter type T = logic [CF.w-1:0]) (input logic clk, input T d, output T q, output logic [7:0] s); for (genvar g = 0; g < 4; g++) begin : f localparam int B = tot(g); logic [P[g]-1:0] r; always_ff @(posedge clk) r <= d[B +: P[g]] ; if (CF.s) assign q[B +: P[g]] = r; else assign q[$bits(T) - B - 1 -: P[g]] = ~r; end always_comb begin s = 0; foreach (P[j]) s += 8'(P[j]) * q[j]; end endmodule
module case_2040000023(input clk, rst, en, f, input [15:0] a, input signed [7:0] b, input [3:0] c, output [11:0] o_sx3r, output [0:0] o_sx3e, output [3:0] o_sx4b, output [11:0] o_sx4r, output [0:0] o_sx4e, output [7:0] o_aq5z, output [7:0] o_aq5w, output [0:0] o_aq5e, output [11:0] o_as6o, output [2:0] o_as6y, output [2:0] o_as6z, output [0:0] o_as6b, output [20:0] o_pp7q, output [7:0] o_pp7s);
logic [1:0] cg1k; always_ff @(negedge clk) cg1k <= ($unsigned(a) + $signed(b)); wire cg1c = cg1k[0] ? clk : (cg1k[1] & clk);
logic [7:0] cg1r; always_ff @(posedge cg1c or posedge rst) if (rst) cg1r <= 3; else cg1r <= a;
wire [15:0] iv2q; wire [4:0] iv2c; assign iv2c[0] = f; wire [15:0] iv2d = $signed(b); c_iv2 #(.W(4), .R(1)) u_iv2 [0:3] (.clk(clk), .rst(rst), .d(iv2d), .ci(iv2c[3:0]), .q(iv2q), .co(iv2c[4:1]));
typedef struct packed {logic [3:0] a; logic signed [3:0] b; logic [1:0][1:0] c;} sx3t; function automatic sx3t sx3mk(input logic signed [3:0] x, sx3t o); sx3mk = o; sx3mk.b = x - o.b; if (o.b < x) sx3mk.c[o.c[0][0]] = 2'(x); endfunction sx3t sx3p, sx3q; sx3t [1:0] sx3h; always_ff @(posedge cg1c) begin sx3p <= sx3mk(4'(b), sx3q); if (sx3p == sx3q) sx3q <= {4'(cg1r), 4'(b), 4'(7'(iv2q))}; else sx3q <= (((b & c) >= (b + c)) & en) ? sx3p : sx3mk(-2, sx3h[0]); sx3h <= {sx3h[0], sx3p}; end wire signed [3:0] sx3b = sx3q.b >>> sx3q.c[1][0]; wire [11:0] sx3r = sx3h[1]; wire sx3e = sx3h[0] != sx3h[1] && sx3p.b > sx3q.b;
typedef struct packed {logic [3:0] a; logic signed [3:0] b; logic [1:0][1:0] c;} sx4t; function automatic sx4t sx4mk(input logic signed [3:0] x, sx4t o); sx4mk = o; sx4mk.b = x * o.b; if (o.b < x) sx4mk.c[o.c[0][0]] = 2'(x); endfunction sx4t sx4p, sx4q; sx4t [1:0] sx4h; always_ff @(posedge clk) begin sx4p <= sx4mk(4'($signed((en ? (4'd5 * c) : (en ? iv2q : -4)))), sx4q); if (sx4p == sx4q) sx4q <= {4'((c ^ '1)), 4'(-6), 4'(4'sd5)}; else sx4q <= f ? sx4p : sx4mk(-2, sx4h[0]); sx4h <= {sx4h[0], sx4p}; end wire signed [3:0] sx4b = sx4q.b >>> sx4q.c[1][0]; wire [11:0] sx4r = sx4h[1]; wire sx4e = sx4h[0] != sx4h[1] && sx4p.b > sx4q.b;
typedef logic [7:0] aq5a [3]; aq5a aq5x, aq5y; logic aq5e; always_ff @(posedge clk) if ((~^sx4e)) aq5x <= aq5y; else aq5x[2] <= b; always_comb begin aq5y = aq5x; for (int j = 0; j < 2; j++) aq5y[j] = aq5x[j+1]; aq5y[2] = ($signed(sx3b[2:1]) & cg1r); aq5e = aq5x == aq5y; end wire [7:0] aq5z = aq5y[0], aq5w = aq5x[2];
logic [0:11] as6v, as6w; logic [0:3][0:4] as6t; always_ff @(posedge clk or posedge rst) if (rst) as6v <= '0; else begin as6v[(0 + int'(7'(a)) % 10) +: 3] <= 3'(1); if (aq5e) as6v[4:6] <= as6v[3:5]; if ((~|aq5w)) as6v <= as6v >> 1; as6t[2'(4'(sx4e))] <= 3'(sx3r); end
always_comb begin as6w = as6v; as6w[3:5] = as6v[(0 + int'(7'(a)) % 10) +: 3]; as6w[0 + int'((a[11:11] << 1)) % 12] ^= en; end wire [2:0] as6y = as6w[(0 + int'(7'(a)) % 10) + 2 -: 3]; wire [2:0] as6z = as6t[0][1:3]; wire as6b = as6v[0] ^ as6t[1][0]; wire [11:0] as6o = as6w;
wire [20:0] pp7q; wire [7:0] pp7s; m_pp7  u_pp7(.clk(clk), .d($signed(c)), .q(pp7q), .s(pp7s));
assign o_sx3r = sx3r;
assign o_sx3e = sx3e;
assign o_sx4b = sx4b;
assign o_sx4r = sx4r;
assign o_sx4e = sx4e;
assign o_aq5z = aq5z;
assign o_aq5w = aq5w;
assign o_aq5e = aq5e;
assign o_as6o = as6o;
assign o_as6y = as6y;
assign o_as6z = as6z;
assign o_as6b = as6b;
assign o_pp7q = pp7q;
assign o_pp7s = pp7s;
endmodule
