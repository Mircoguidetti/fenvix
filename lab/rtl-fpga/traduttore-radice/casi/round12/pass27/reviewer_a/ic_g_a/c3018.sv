//C clk=2
module sub_c3018 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c3018(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
wire [7:0] k0 = 1;
logic [7:0] k1; initial k1 = 6;
logic signed [32:0] k2 = 5; always_ff @(posedge clk) k2 <= 5;
logic signed [7:0] k3; always_ff @(posedge clk) if (k3 != k3) k3 <= a;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*1 +: 3]; return t / x[9:6]; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[7:4]) 0: return x; 1, 2: return y - x; default: return x[y -: 2]; endcase endfunction
assign o0 = f1((a ^ 3'd2), k1);
always_ff @(posedge clk) o1 <= |((a[PS.f] ==? 4'b1?0?));
always_comb if (!(z)) o2 = (k0 / ta.b[(z ? 7 : 7) -: 3]); else o2 = (w[12 -: 17] < k0);
always_comb begin o3 = 4'd9; case ((sa.f[0 -: 3] ^ m[1][(k3 + 6)])) 4'b1?0?: o3 = (ta.b[k3 -: 17] * ta.b[k3]); ta.a[k1 +: 5]: o3 = g[1][0 +: 5]; default: o3 = o3 + sa.f[T[3] +: 17]; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 4; i++) begin if (|k0) o4 = o4 + m[i+2]; o4 = o4 ^ (8'haa * k1); end end
sub_c3018 #(5) u(clk, (m[a[2:0]] < $bits(sa)), (|k1 ? k3 : sa), o5[15:0]); assign o5[31:16] = (m[a[2:0]][k1] + w[40:3]);
wire [8:0] x6 = (k3 >> k0); always_ff @(posedge clk) if (z) o6[k2 +: 8] <= (sa.f >> w[k1]); else o6 <= x6 - sa[k3 +: 2];
assign o7 = {g[k2 +: 5], 2'(ta.b[10:6])};
endmodule
