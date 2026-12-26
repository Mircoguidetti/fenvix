//C clk=2
module sub_c3011 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c3011(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
logic [7:0] k0; initial k0 = 1;
wire [32:0] k1 = 0;
logic [0:0] k2; always_comb begin k2 = 6; if (z) k2 = 6; end
logic [0:0] k3; always_comb begin k3 = 0; if (z) k3 = 0; end
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*4 +: 3]; return t + x[7]; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[7:4]) 0: return x; x[1:0]: return y - 0; default: return x[y -: 2]; endcase endfunction
assign o0 = (|k2 ? $signed(m[1][(k2 + 7)]) : (k1 << k0));
always_ff @(posedge clk) o1 <= ((3'd2 << a) >>> (g[k2] ^ k0));
always_comb if (!(k3)) o2 = (k2 >> ta.b[12]); else o2 = $signed(ta.b[k3 -: 17]);
always_comb begin o3 = sa.f[k2 +: 1]; casez ((ta.a[(k3 + 4) -: 3] ? c : sa[k1 -: 8])) w[k3]: o3 = ~(a[k2 +: 3]); 4'd9: o3 = k2; default: o3 = o3 + ta.a[k2]; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 4; i++) begin if (|k0) o4 = o4 + a[i*2 +: 3]; o4 = o4 ^ (ta.a[6 +: 17] / T[i&3]); end end
sub_c3011 #(12) u(clk, (w[(c + 5) -: 8] + a[12]), ((z == w[40:3]) ? a[(c + 5)] : k1), o5[15:0]); assign o5[31:16] = (3'd5 + m[1][(c + 5)]);
wire [3:0] x6 = (k3 - k3); always_ff @(posedge clk) if (z) o6[k3 +: 8] <= (k1 - k2); else o6 <= x6 * m[1][c];
assign o7 = {m[a[2:0]][k3 -: 3], 1'(sa[3 -: 8])};
endmodule
