//C clk=2@0,ck=6@1 rst
package z_pp3; typedef struct packed {int unsigned w; logic [3:0] k; bit s;} cf_t; localparam int L [3] = '{6, 1, 7}; function automatic int tot(int m); tot = 0; for (int j = 0; j < m; j++) tot += L[j]; endfunction localparam cf_t C = '{w: tot(3), k: 4'(tot(2) * 3), s: 1'b1}; endpackage
module m_pp3 import z_pp3::*; #(parameter cf_t CF = C, parameter int P [3] = L, parameter type T = logic [CF.w-1:0]) (input logic clk, input T d, output T q, output logic [7:0] s); for (genvar g = 0; g < 3; g++) begin : f localparam int B = tot(g); logic [P[g]-1:0] r; always_ff @(posedge clk) r <= d[B +: P[g]] ^ P[g]; if (CF.s) assign q[B +: P[g]] = r; else assign q[$bits(T) - B - 1 -: P[g]] = ~r; end always_comb begin s = 0; foreach (P[j]) s += 8'(P[j]) * q[j]; end endmodule
module case_2040000009(input clk, ck, rst, en, f, input [15:0] a, input signed [7:0] b, input [3:0] c, output [7:0] o_as1o, output [1:0] o_as1y, output [2:0] o_as1z, output [0:0] o_as1b, output [32:0] o_as2o, output [1:0] o_as2y, output [2:0] o_as2z, output [0:0] o_as2b, output [13:0] o_pp3q, output [7:0] o_pp3s, output [3:0] o_aq4z, output [3:0] o_aq4w, output [0:0] o_aq4e);
logic signed [0:7] as1v, as1w; logic [0:3][0:4] as1t; always_ff @(posedge clk) if (rst) as1v <= '1; else begin as1v[(0 + int'(((en ? {4'(b), f} : $unsigned(b)) >>> 2)) % 7) +: 2] <= {2'({2'($signed(1)), f}), c[1]}; if (f) as1v[6:7] <= as1v[0:1]; if (en) as1v <= as1v >>> 1; as1t[2'((a[11] ? ~((f ? a : b)) : b))] <= 5'(b); end
always_comb begin as1w = as1v; as1w[0:1] = as1v[(0 + int'(((en ? {4'(b), f} : $unsigned(b)) >>> 2)) % 7) + 1 -: 2]; as1w[0 + int'(({4'(7'(a)), (f || !en)} + (b + (a >>> 2)))) % 8] ^= (|b); end wire [1:0] as1y = as1w[(0 + int'(((en ? {4'(b), f} : $unsigned(b)) >>> 2)) % 7) + 1 -: 2]; wire [2:0] as1z = as1t[3][1:3]; wire as1b = as1v[0] ^ as1t[1][4]; wire [7:0] as1o = as1w;
logic signed [2:34] as2v, as2w; logic [0:3][4:0] as2t; always_ff @(posedge ck) if (rst) as2v <= '0; else begin as2v[(2 + int'(as1o) % 32) + 1 -: 2] <= 2'($unsigned(~((as1y << 2)))); if ((((as1o >> c[1:0]) >= (c - b)) & (en && !as1b))) as2v[18:19] <= as2v[5:6]; if (c[1]) as2v <= as2v << 1; as2t[2'((((f || !f) ? c : (as1z & b)) >>> 1))] <= (as1z[1:1] | ((c / 8'sd7) - 5'd2)); end
always_comb begin as2w = as2v; as2w[5:6] = as2v[(2 + int'(as1o) % 32) +: 2]; as2w[2 + int'(as1o) % 33] ^= (|as1z); end wire [1:0] as2y = as2w[(2 + int'(as1o) % 32) +: 2]; wire [2:0] as2z = as2t[0][3:1]; wire as2b = as2v[2] ^ as2t[1][4]; wire [32:0] as2o = as2w;
wire [13:0] pp3q; wire [7:0] pp3s; m_pp3 #(.CF(z_pp3::cf_t'{w: 14, k: 5, s: 0})) u_pp3(.clk(ck), .d(17'(as1z)), .q(pp3q), .s(pp3s));
typedef logic [3:0] aq4a [3]; aq4a aq4x, aq4y; logic aq4e; always_ff @(posedge ck) if (as2b) aq4x <= en ? aq4y : aq4x; else aq4x[1] <= ((4'(as1y) | (pp3q & '1)) | (as1z[0:0] & ~(as1b))); always_comb begin aq4y = aq4x; for (int j = 0; j < 2; j++) aq4y[j] = aq4x[j+1]; aq4y[2] = ((as1b ? (as1b ? as1z : as1y) : $signed(as2z)) >>> 1); aq4e = aq4x == aq4y; end wire [3:0] aq4z = aq4y[0], aq4w = aq4x[2];
assign o_as1o = as1o;
assign o_as1y = as1y;
assign o_as1z = as1z;
assign o_as1b = as1b;
assign o_as2o = as2o;
assign o_as2y = as2y;
assign o_as2z = as2z;
assign o_as2b = as2b;
assign o_pp3q = pp3q;
assign o_pp3s = pp3s;
assign o_aq4z = aq4z;
assign o_aq4w = aq4w;
assign o_aq4e = aq4e;
endmodule
