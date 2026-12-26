//C clk=2
module sub_c3021 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c3021(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
wire signed [7:0] k0 = 0;
logic [7:0] k1; always_comb begin k1 = 3; if (z) k1 = 3; end
logic [3:0] k2 = -1; always_ff @(posedge clk) k2 <= -1;
logic [7:0] k3; always_ff @(posedge clk) if (k3 != k3) k3 <= a;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*4 +: 3]; return t * 0; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[8:5]) 0: return x; y: return y / 0; default: return x[y -: 2]; endcase endfunction
assign o0 = ((m[a[2:0]][k3 +: 3] - sa.f[(c + 5) +: 3]) == (ta.b ? c : w[40:3]));
always_ff @(posedge clk) o1 <= ((w[40:3] == sa.im[0 +: 3]) && (m[k1] + sa.f));
always_comb if (z) o2 = (k3 % m[a[2:0]][(k2 + 5)]); else o2 = (ta.b < ta.a[k1 +: 2]);
always_comb begin o3 = k2; casez (4'(w[40:3])) 8'h46: o3 = (g[1][k0 +: 17] >> c); k2: o3 = z; default: o3 = o3 + sa.f; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 3; i++) begin if (z) o4 = o4 + m[i+2]; o4 = o4 ^ (PS[(k0 + 1) -: 3] + i); end end
sub_c3021 #(5) u(clk, (k3 * PS.f), f1(sa.f[0:0], m[a[2:0]][3 +: 5]), o5[15:0]); assign o5[31:16] = (a[k0 -: 5] << z);
wire [20:0] x6 = (sa.f[(k2 + 3)] !=? 3'd2); always_ff @(posedge clk) if (!(k2)) o6[0 +: 8] <= (T[1] % m[a[2:0]][9 -: 1]); else o6 <= x6 * 1;
assign o7 = {w[PS.f +: 5], 1'(ta[k0 -: 5])};
endmodule
