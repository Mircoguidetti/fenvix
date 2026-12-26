//C clk=2
module sub_c3019 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c3019(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
logic [32:0] k0 = 7; always_ff @(posedge clk) k0 <= 7;
logic signed [32:0] k1; always_ff @(posedge clk) if (k1 != k1) k1 <= a;
wire signed [32:0] k2 = 2;
logic signed [2:0] k3; always_ff @(posedge clk) if (k3 != k3) k3 <= a;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*4 +: 3]; return t * 0; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[8:5]) 0: return x; x[1:0]: return y / 0; default: return x[y -: 2]; endcase endfunction
assign o0 = ((sa[12:6] + $clog2(68)) >= (k3 & a[8:5]));
always_ff @(posedge clk) o1 <= ($signed(m[1]) - (!(k0) ? m[a[2:0]][k2 +: 5] : $bits(sa)));
always_comb if (z) o2 = (k1 << c); else o2 = ~(c);
always_comb begin o3 = ta.b[3 +: 17]; case ((!($bits(sa)) ? sa.im[k1 -: 8] : a[k2 +: 1])) 8'bxx10: o3 = (k3 - k2); 4'b1?0?: o3 = a[(k2 * 5)]; default: o3 = o3 + k2; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 5; i++) begin if (|k0) o4 = o4 + T[i%4]; o4 = o4 ^ (z * T[i&3]); end end
sub_c3019 #(8) u(clk, (ta.a[7:5] | k1), $signed(m[1][a[2:0] +: 3]), o5[15:0]); assign o5[31:16] = (|k1 ? a[0] : m[a[2:0]][T[3] +: 5]);
wire [8:0] x6 = f1(k0, sa.im); always_ff @(posedge clk) if (|k0) o6[k3 +: 8] <= (4'sd3 & sa.im[k1]); else o6 <= x6 % g[k0][(k3 * 2) -: 1];
assign o7 = {m[a[2:0]][(k1 + 5) -: 17], 1'(k2)};
endmodule
