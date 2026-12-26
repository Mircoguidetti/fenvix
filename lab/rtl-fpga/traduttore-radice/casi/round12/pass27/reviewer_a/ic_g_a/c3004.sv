//C clk=2
module sub_c3004 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c3004(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
wire signed [32:0] k0 = 1;
logic [0:0] k1 = 2; always_ff @(posedge clk) k1 <= 2;
wire signed [7:0] k2 = 5;
wire [3:0] k3 = 5;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*4 +: 3]; return t / y; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[7:4]) 0: return x; y: return y / x; default: return x[y -: 2]; endcase endfunction
assign o0 = ((k2 >> k3) | (c + m[k0]));
always_ff @(posedge clk) o1 <= (w[6:0] ? (ta.a + ta.b[k0 +: 3]) : ~(z));
always_comb if ((g[1][12 -: 3] != 3)) o2 = (PS ? a[6:5] : w[40:3]); else o2 = $signed(g[1][k2 +: 5]);
always_comb begin o3 = g[1][k3 -: 3]; casez ($signed(g[k3][8:5])) a: o3 = (a[a[2:0] +: 8] + k1); k1: o3 = m[1][(k2 + 7)]; default: o3 = o3 + sa[k2]; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 4; i++) begin if (!(k1)) o4 = o4 + m[i+2]; o4 = o4 ^ (PS[11:9] % i); end end
sub_c3004 #(12) u(clk, (m[1][T[3] -: 2] ? g[1][k2 +: 1] : z), (PS[11:9] - k3), o5[15:0]); assign o5[31:16] = (m[k2][(k2 + 8)] & sa[8:2]);
wire [8:0] x6 = $signed(PS[(c + 5)]); always_ff @(posedge clk) if (z) o6[k1 +: 4] <= (ta && k2); else o6 <= x6 * ta[(k0 * 3) -: 17];
assign o7 = {ta.b[k1 -: 2], 2'(m[a[2:0]][k1])};
endmodule
