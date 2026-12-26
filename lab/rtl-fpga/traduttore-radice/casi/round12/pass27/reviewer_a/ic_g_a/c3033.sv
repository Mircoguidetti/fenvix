//C clk=2
module sub_c3033 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c3033(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
wire signed [2:0] k0 = 7;
wire signed [7:0] k1 = -1;
logic [1:0] k2; always_comb begin k2 = 0; if (z) k2 = 0; end
wire signed [3:0] k3 = 3;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*1 +: 3]; return t + y; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[y+:2]) 0: return x; y: return y * x; default: return x[y -: 2]; endcase endfunction
assign o0 = ((0 - k1) + (a[(k0 * 5)] - T[2]));
always_ff @(posedge clk) o1 <= ((k3 ^ sa.f) && ~(g[1][10:6]));
always_comb if (z) o2 = 33'(T[1]); else o2 = (ta.b[(c + 5)] ? a : k1);
always_comb begin o3 = a[a[2:0] +: 1]; case ((k3 < m[1][6 +: 3])) 8'bxx10: o3 = (ta | w[40:3]); 4'sd2: o3 = g[k1][0:0]; default: o3 = o3 + PS[(c + 5) -: 5]; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 4; i++) begin if (m[k0][(k1 * 5) -: 3]) o4 = o4 + m[i+2]; o4 = o4 ^ (k0 / T[i&3]); end end
sub_c3033 #(12) u(clk, f0(g[k1 -: 5], sa[0]), (z | k3), o5[15:0]); assign o5[31:16] = (ta.a[(k0 + 7)] * c);
wire [3:0] x6 = (2 ** k3); always_ff @(posedge clk) if (z) o6[0 +: 4] <= (PS[k1] | -3'sd2); else o6 <= x6 - g[1][0 -: 17];
assign o7 = {g[3:0], 2'(m[k0][12:6])};
endmodule
