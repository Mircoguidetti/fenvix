//C clk=2
module sub_c3023 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c3023(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
wire signed [0:0] k0 = 6;
logic signed [1:0] k1; always_comb begin k1 = 5; if (z) k1 = 5; end
logic signed [7:0] k2; initial k2 = 3;
wire signed [3:0] k3 = 3;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*4 +: 3]; return t % 0; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[y+:2]) 0: return x; y: return y / 2; default: return x[y -: 2]; endcase endfunction
assign o0 = ((2 ** k3) * (z ^ ta.a));
always_ff @(posedge clk) o1 <= $signed(m[k1][(k0 * 2)]);
always_comb if ((m[1][k0 -: 1] != m[1][k1 +: 2])) o2 = (k3 + g[(k1 * 3)]); else o2 = f1(g, sa.im[k3 -: 1]);
always_comb begin o3 = T[3]; case ((ta.b[9] < g[1][k3 +: 5])) 2: o3 = (z ? ta.b[T[2] +: 3] : g[1][(k3 + 5) +: 2]); PS.f: o3 = ta.b[$clog2(200) +: 1]; default: o3 = o3 + -3'sd3; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 2; i++) begin if (g[(k0 + 6) -: 17]) o4 = o4 + m[i+2]; o4 = o4 ^ (m[k1][T[3]] * T[i&3]); end end
sub_c3023 #(8) u(clk, (ta[k1] - a[a[2:0]]), (ta.a[11 +: 8] >> a), o5[15:0]); assign o5[31:16] = (m[a[2:0]][12] * sa.f[$clog2(200)]);
wire [8:0] x6 = (k0 % k3); always_ff @(posedge clk) if (!(m[k0][(k1 * 3) +: 2])) o6[k0 +: 8] <= (PS.op + PS.op); else o6 <= x6 + a;
assign o7 = {a[6 +: 2], 2'(a)};
endmodule
