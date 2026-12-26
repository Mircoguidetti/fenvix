//C clk=2
module sub_c3026 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c3026(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
wire signed [7:0] k0 = 1;
logic [0:0] k1; always_ff @(posedge clk) if (k1 != k1) k1 <= a;
wire [32:0] k2 = 0;
logic signed [2:0] k3; initial k3 = -1;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*1 +: 3]; return t * x[9:6]; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[y+:2]) 0: return x; y: return y / 2; default: return x[y -: 2]; endcase endfunction
assign o0 = ((sa.f[(k2 + 5) +: 8] | PS.op) + 33'(m[a[2:0]][k3]));
always_ff @(posedge clk) o1 <= (33'(m[a[2:0]][(k2 + 8)]) % (g[k2][9:5] & m[a[2:0]][k1 -: 1]));
always_comb if (g[k0][k3 +: 2]) o2 = (ta[k2 +: 2] * k0); else o2 = (sa.f[12 +: 3] * T[1]);
always_comb begin o3 = ta[(k3 + 5)]; case (4'(3'd3)) k3: o3 = (|k3 ? g[(k1 * 3) +: 5] : $clog2(32)); 4'd9: o3 = c; default: o3 = o3 + PS[k3 -: 8]; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 5; i++) begin if (z) o4 = o4 + g[i]; o4 = o4 ^ (ta.b[0] * i); end end
sub_c3026 #(12) u(clk, (sa[(k0 * 4) -: 8] * PS[(k0 + 4) -: 8]), (w[(k1 * 5) -: 8] === PS[6]), o5[15:0]); assign o5[31:16] = (a[(k1 + 5) +: 5] | ta[k2]);
wire [8:0] x6 = (w[40:3] & k2); always_ff @(posedge clk) if ((ta.a[3:2] != m[1][k0 +: 1])) o6[a[2:0] +: 4] <= (|k0 ? ta.b[k1] : g[1]); else o6 <= x6 - PS;
assign o7 = {m[1][(k2 + 5) -: 2], 1'(k1)};
endmodule
