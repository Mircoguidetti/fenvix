//C clk=2
module sub_c3034 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c3034(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
wire [32:0] k0 = 5;
logic signed [7:0] k1 = 1; always_ff @(posedge clk) k1 <= 1;
logic signed [1:0] k2; always_ff @(posedge clk) if (k2 != k2) k2 <= a;
logic signed [3:0] k3; initial k3 = 6;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*1 +: 3]; return t % x[7]; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[y+:2]) 0: return x; y: return y * 2; default: return x[y -: 2]; endcase endfunction
assign o0 = ((PS[k2] || g[k0]) - $signed(sa.f[(k0 * 4)]));
always_ff @(posedge clk) o1 <= ^((a[3:0] + sa.im[(k2 + 6) +: 8]));
always_comb if (sa) o2 = ((k3 < sa[k1]) ? a[12] : m[1][(k1 * 5)]); else o2 = 33'(k0);
always_comb begin o3 = m[k2][PS.f]; casez ($signed(a[(k2 + 7)])) k0: o3 = !(PS.f); 8'bxx10: o3 = k2; default: o3 = o3 + w[T[2]]; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 5; i++) begin if (!(k3)) o4 = o4 + T[i%4]; o4 = o4 ^ (k0 / k2); end end
sub_c3034 #(5) u(clk, (w !=? 4'b1?0?), (!(g[(z ? 7 : 7) +: 1]) ? k1 : 4'sd7), o5[15:0]); assign o5[31:16] = (g[1] % m[k3][k3]);
wire [3:0] x6 = (|k3 ? PS[k3 -: 5] : k2); always_ff @(posedge clk) if (z) o6[k1 +: 4] <= 33'(k2); else o6 <= x6 % 6;
assign o7 = {g[(k2 * 3)], 1'(PS[11:9])};
endmodule
