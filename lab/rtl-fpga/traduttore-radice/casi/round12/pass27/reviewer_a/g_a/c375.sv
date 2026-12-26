//C clk=2
module sub_c375 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c375(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
logic [3:0] k0; assign k0 = 6;
logic signed [0:0] k1; always_comb begin k1 = 6; if (z) k1 = 6; end
logic [3:0] k2; initial k2 = 2;
logic [1:0] k3; assign k3 = k1 - k2;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*1 +: 3]; return t / x[9:6]; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[8:5]) 0: return x; y: return y / 2; default: return x[y -: 2]; endcase endfunction
assign o0 = ((m[1][0 +: 1] ? ta.b[k3 -: 5] : w[40:3]) ^ (ta.b[k1 +: 5] >>> PS[6:5]));
always_ff @(posedge clk) o1 <= ((2 ** k3) / (m[k2][7:5] ? m[k3] : m[k0][10:5]));
always_comb if (z) o2 = (|k3 ? PS : sa.im[k2 -: 17]); else o2 = (g[(k3 + 3)] || k0);
always_comb begin o3 = m[k0][0 +: 8]; case ((k3 * $clog2(12))) k1: o3 = (k0 % m[a[2:0]]); 8'bxx10: o3 = sa[(k0 + 6) +: 1]; default: o3 = o3 + m[a[2:0]][c]; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 4; i++) begin if (|k0) o4 = o4 + g[i]; o4 = o4 ^ (sa.f[a[2:0]] * T[i&3]); end end
sub_c375 #(12) u(clk, (ta & m[1][8:5]), (|k0 ? sa.im[k3 +: 17] : k1), o5[15:0]); assign o5[31:16] = (m[k1][k2] != w[40:3]);
wire [3:0] x6 = (g[k1 +: 2] === PS[(k0 * 5) -: 8]); always_ff @(posedge clk) if (sa.im[k0]) o6[k0 +: 4] <= (g[1][k1] | a); else o6 <= x6 + ta.b;
assign o7 = {g, 2'(a)};
endmodule
