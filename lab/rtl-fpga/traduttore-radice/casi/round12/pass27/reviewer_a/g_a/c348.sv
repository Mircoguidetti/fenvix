//C clk=2
module sub_c348 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c348(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
wire [32:0] k0 = 0;
logic [7:0] k1; always_comb begin k1 = 7; if (z) k1 = 7; end
logic signed [7:0] k2; always_comb begin k2 = 7; if (z) k2 = 7; end
wire [2:0] k3 = 0;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*4 +: 3]; return t / y; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[7:4]) 0: return x; y: return y / x; default: return x[y -: 2]; endcase endfunction
assign o0 = (!(ta.a[12 -: 1]) ? (k3 & m[1][(k2 + 2) -: 5]) : (2 ** k2));
always_ff @(posedge clk) o1 <= f0((|k3 ? g[c -: 3] : m[a[2:0]][k1 -: 17]), g[(k0 * 3) -: 17]);
always_comb if (!(w[40:3])) o2 = -($bits(sa)); else o2 = (k2 | m[k3][(k2 + 7) -: 1]);
always_comb begin o3 = -3'sd3; case ((g[(k1 * 3)] | c)) 8'bxx10: o3 = (ta.a[(k1 + 8) +: 2] ? m[1] : ta[(k2 + 3) -: 2]); 4'd9: o3 = w[8:6]; default: o3 = o3 + sa.f[7:6]; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 2; i++) begin if (!(a)) o4 = o4 + ta[i*6 +: 7]; o4 = o4 ^ (z % i); end end
sub_c348 #(5) u(clk, (m[k0][(k3 + 7) -: 5] !=? 8'b?1xx0), (g[1][k3] * w[PS.f]), o5[15:0]); assign o5[31:16] = 12'(8'h9b);
wire [20:0] x6 = (2 ** k0); always_ff @(posedge clk) if (!(k2)) o6[a[2:0] +: 4] <= -(k2); else o6 <= x6 - k2;
assign o7 = {sa[$clog2(200) +: 17], 2'(4'sd0)};
endmodule
