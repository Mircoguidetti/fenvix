//C clk=2
module sub_c3012 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c3012(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
logic signed [0:0] k0; always_comb begin k0 = 1; if (z) k0 = 1; end
logic [32:0] k1; always_ff @(posedge clk) if (k1 != k1) k1 <= a;
logic [0:0] k2; always_ff @(posedge clk) if (k2 != k2) k2 <= a;
logic [7:0] k3; assign k3 = k0 & 0;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*4 +: 3]; return t * x[9:6]; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[y+:2]) 0: return x; y: return y / 0; default: return x[y -: 2]; endcase endfunction
assign o0 = ((z ? ta.a[k1] : z) ==? 8'b?1xx0);
always_ff @(posedge clk) o1 <= f0((PS[11:9] >> g[1][2:0]), m[a[2:0]][k0 +: 17]);
always_comb if (|k3) o2 = (2 ** k2); else o2 = f0(sa.f[(k3 * 5)], k3);
always_comb begin o3 = g[1][(k0 * 3) +: 2]; case ((g[7:2] ? ta.a : k1)) k3: o3 = 33'(-3'sd2); -3'sd2: o3 = k0; default: o3 = o3 + k2; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 5; i++) begin if (g[1]) o4 = o4 + T[i%4]; o4 = o4 ^ (g[12] * i); end end
sub_c3012 #(12) u(clk, (a[0 -: 17] + sa.f[4:2]), (w - sa.im), o5[15:0]); assign o5[31:16] = (PS.op - k2);
wire [8:0] x6 = (k0 == g[1][T[2]]); always_ff @(posedge clk) if (PS[c]) o6[a[2:0] +: 8] <= (!(4'sd7) ? g[k0 +: 2] : a); else o6 <= x6 * g[$clog2(200) +: 5];
assign o7 = {g[k3 +: 8], 2'(-3'sd3)};
endmodule
