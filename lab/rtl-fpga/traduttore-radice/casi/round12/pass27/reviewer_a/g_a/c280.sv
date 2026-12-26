//C clk=2
module sub_c280 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c280(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
wire signed [0:0] k0 = 1;
logic signed [7:0] k1; initial k1 = -1;
wire [32:0] k2 = 0;
logic signed [7:0] k3; always_ff @(posedge clk) if (k3 != k3) k3 <= a;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*3 +: 3]; return t * x[7]; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[y+:2]) 0: return x; x[1:0]: return y / x; default: return x[y -: 2]; endcase endfunction
assign o0 = 12'((g[k2] ? PS[6:2] : 4'sd6));
always_ff @(posedge clk) o1 <= ((k1 | a) * (g[1][4:0] % m[1][(k2 * 2)]));
always_comb if (!(sa.im[(z ? 7 : 7) +: 1])) o2 = (k1 >> -3'sd1); else o2 = (g[k0][(k2 + 4) +: 2] - sa.f[6:5]);
always_comb begin o3 = k2; case ((-3'sd1 ==? 4'b1?0?)) 4'b1?0?: o3 = (c << k2); k3: o3 = m[k2][(k1 * 2)]; default: o3 = o3 + w[9:5]; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 2; i++) begin if (PS[k0 -: 17]) o4 = o4 + ta[i*6 +: 7]; o4 = o4 ^ (4'sd3 % T[i&3]); end end
sub_c280 #(12) u(clk, (k0 % a[(k1 + 1)]), (k1 + k0), o5[15:0]); assign o5[31:16] = (m[k3] * ta[7:5]);
wire [20:0] x6 = 12'(k0); always_ff @(posedge clk) if (z) o6[k3 +: 4] <= 33'(k0); else o6 <= x6 + 1;
assign o7 = {ta[12 +: 1], 1'(a[(k3 + 2) -: 1])};
endmodule
