//C clk=2
module sub_c3014 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c3014(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
logic [32:0] k0; always_comb begin k0 = 6; if (z) k0 = 6; end
wire signed [1:0] k1 = 6;
logic signed [7:0] k2 = 5; always_ff @(posedge clk) k2 <= 5;
wire [7:0] k3 = 2;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*3 +: 3]; return t * y; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[y+:2]) 0: return x; y: return y * 2; default: return x[y -: 2]; endcase endfunction
assign o0 = ~((w[40:3] === a[12 -: 3]));
always_ff @(posedge clk) o1 <= ((w[3:2] >> g[k1]) >>> (sa.f[k0 -: 8] ^ g[1][(k1 + 6) +: 17]));
always_comb if ((c != ta.a[(k2 + 5) -: 5])) o2 = (w[40:3] * c); else o2 = ~(c);
always_comb begin o3 = $clog2(76); casez ((k1 >> ta[T[3]])) k1: o3 = (m[k2][(k0 + 3)] % c); k3: o3 = w[14]; default: o3 = o3 + w[12]; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 5; i++) begin if (|k3) o4 = o4 + m[i+2]; o4 = o4 ^ (k2 / k2); end end
sub_c3014 #(12) u(clk, (k0 - w[(k2 * 4)]), (k2 | m[1][(k0 * 5) +: 1]), o5[15:0]); assign o5[31:16] = f0(k3, a);
wire [8:0] x6 = ^(a); always_ff @(posedge clk) if (sa.f[(k1 + 1) +: 8]) o6[k3 +: 8] <= (T[3] && ta.a[k1]); else o6 <= x6 + ta;
assign o7 = {ta.a[3], 2'(PS[(k0 * 4)])};
endmodule
