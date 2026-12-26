//C clk=2
module sub_c3016 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c3016(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
logic [3:0] k0 = 0; always_ff @(posedge clk) k0 <= 0;
logic signed [3:0] k1; initial k1 = 5;
logic signed [7:0] k2; assign k2 = k0 & 0;
logic signed [3:0] k3; initial k3 = 0;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*1 +: 3]; return t + 0; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[8:5]) 0: return x; y: return y - 2; default: return x[y -: 2]; endcase endfunction
assign o0 = (12'(c) + (w[PS.f +: 17] >= g[k0 -: 3]));
always_ff @(posedge clk) o1 <= ((k3 - ta.a[k3]) >= (w[6:6] * sa[3:2]));
always_comb if (!(k2)) o2 = f1(ta.a[8:5], m[a[2:0]]); else o2 = (k1 * g);
always_comb begin o3 = m[1][k1 +: 5]; case ((g >>> z)) -3'sd2: o3 = ((PS.f != c) ? m[a[2:0]][k0 +: 5] : k0); k1: o3 = 3'd6; default: o3 = o3 + 4'sd1; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 5; i++) begin if (z) o4 = o4 + m[i*2]; o4 = o4 ^ (a[(k3 + 5) +: 3] / i); end end
sub_c3016 #(12) u(clk, (k1 | sa.f[12:6]), (g[(k3 + 1) +: 8] ^ k3), o5[15:0]); assign o5[31:16] = (k1 % m[k0]);
wire [3:0] x6 = (k0 === k1); always_ff @(posedge clk) if (g[(k2 + 3) -: 3]) o6[0 +: 8] <= (|k2 ? m[a[2:0]][k0 +: 8] : k2); else o6 <= x6 % 4'sd0;
assign o7 = {m[1][k1], 1'(m[a[2:0]][a[2:0]])};
endmodule
