//C clk=2
module sub_c122 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c122(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
logic signed [1:0] k0; always_comb begin k0 = -1; if (z) k0 = -1; end
wire signed [2:0] k1 = 5;
logic signed [32:0] k2; assign k2 = k0 ^ 3;
logic [32:0] k3; always_ff @(posedge clk) if (k3 != k3) k3 <= a;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*3 +: 3]; return t + y; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[7:4]) 0: return x; y: return y - 2; default: return x[y -: 2]; endcase endfunction
assign o0 = ((|k2 ? k3 : sa.im[k1 -: 3]) + (z ? ta : g[1][11:6]));
always_ff @(posedge clk) o1 <= ((w[40:3] - a) / (2 ** k1));
always_comb if (sa.f[(k3 + 6) +: 8]) o2 = (m[k2][(k2 * 3)] & k0); else o2 = (PS[k1 -: 17] >>> g[k1 -: 8]);
always_comb begin o3 = PS[11:9]; casez ((ta[(c + 5)] != ta[(k3 + 2)])) m[1][6 +: 17]: o3 = (ta.b[6] ^ g); T[2]: o3 = 3; default: o3 = o3 + w[T[3] +: 5]; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 5; i++) begin if (z) o4 = o4 + a[i*2 +: 3]; o4 = o4 ^ (c + i); end end
sub_c122 #(8) u(clk, ($bits(sa) * w[k2 +: 1]), (PS[k2 +: 17] % sa[k3 -: 1]), o5[15:0]); assign o5[31:16] = 33'(g[T[3] -: 17]);
wire [8:0] x6 = f1(ta[10:5], ta.b[(k0 + 1) +: 1]); always_ff @(posedge clk) if (|k3) o6[0 +: 4] <= (g[1][6:5] != m[k3][c +: 2]); else o6 <= x6 * k0;
assign o7 = {a[(k0 + 5) +: 5], 1'(g[k0][(k1 + 3)])};
endmodule
