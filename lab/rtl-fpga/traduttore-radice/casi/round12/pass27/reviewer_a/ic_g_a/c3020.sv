//C clk=2
module sub_c3020 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c3020(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
wire [0:0] k0 = 3;
logic [3:0] k1; assign k1 = k0 % 3;
wire [2:0] k2 = 6;
logic signed [1:0] k3; always_ff @(posedge clk) if (k3 != k3) k3 <= a;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*3 +: 3]; return t * x[7]; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[y+:2]) 0: return x; x[1:0]: return y / 0; default: return x[y -: 2]; endcase endfunction
assign o0 = f0(12'(w[k1 +: 1]), ta.a[(c + 5) -: 1]);
always_ff @(posedge clk) o1 <= |((m[a[2:0]][11:6] * $clog2(28)));
always_comb if (|k2) o2 = (2 ** k2); else o2 = (w[c] | sa.f[7:5]);
always_comb begin o3 = m[1]; casez ((g[(k0 + 2)] !=? 8'b?1xx0)) 4'b1?0?: o3 = (z + k0); k0: o3 = sa[(k0 * 3) -: 5]; default: o3 = o3 + k3; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 3; i++) begin if ((m[k0][(k2 + 8) -: 17] == c)) o4 = o4 + ta[i*6 +: 7]; o4 = o4 ^ (a[(k3 + 8) -: 5] / T[i&3]); end end
sub_c3020 #(5) u(clk, (sa.f[T[2] -: 17] * 3'd2), 8'(ta.a[k2]), o5[15:0]); assign o5[31:16] = (m[k1][a[2:0]] * c);
wire [20:0] x6 = f1(4'sd7, PS[(k3 + 7) +: 5]); always_ff @(posedge clk) if (PS[(k3 * 3)]) o6[0 +: 8] <= (sa.im[(k2 + 3)] * k2); else o6 <= x6 + $clog2(45);
assign o7 = {a, 2'(m[k3][11 +: 2])};
endmodule
