//C clk=2
module sub_c384 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c384(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
logic signed [7:0] k0; initial k0 = -1;
wire [32:0] k1 = 0;
logic signed [3:0] k2; initial k2 = 0;
logic signed [3:0] k3; always_comb begin k3 = 7; if (z) k3 = 7; end
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*4 +: 3]; return t % x[7]; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[y+:2]) 0: return x; 1, 2: return y / x; default: return x[y -: 2]; endcase endfunction
assign o0 = ((k3 >>> k1) - (8'h7e >> g[k3][(k0 + 4)]));
always_ff @(posedge clk) o1 <= (f0(z, m[k1][(k2 + 5)]) >> (ta inside {PS.op, [k0:4'd9], 5}));
always_comb if ((a != g[k3 -: 2])) o2 = (g[k2][10:5] - k2); else o2 = (k0 % k2);
always_comb begin o3 = c; case (f0(ta.a[$clog2(200) -: 3], m[a[2:0]][(k0 + 2) +: 5])) PS[11:9]: o3 = $signed(g[k3][(z ? 7 : 7) -: 1]); 8'bxx10: o3 = m[k2][(k2 + 5)]; default: o3 = o3 + k3; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 2; i++) begin if (m[a[2:0]][5:5]) o4 = o4 + T[i%4]; o4 = o4 ^ (sa.im[7:6] % k1); end end
sub_c384 #(5) u(clk, (m[k2][11:6] % $clog2(74)), (g[k2][(k3 + 6)] || k3), o5[15:0]); assign o5[31:16] = (PS[k1] % g[a[2:0] -: 3]);
wire [20:0] x6 = ((m[1][5:2] < c) ? 4'sd0 : g); always_ff @(posedge clk) if (sa.im[k3]) o6[k3 +: 4] <= f0(k3, m[1][k0 +: 1]); else o6 <= x6 + sa[k0 -: 8];
assign o7 = {a, 2'(4'sd4)};
endmodule
