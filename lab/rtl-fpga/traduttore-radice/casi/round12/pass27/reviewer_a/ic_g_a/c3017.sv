//C clk=2
module sub_c3017 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c3017(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
wire signed [2:0] k0 = 7;
wire signed [0:0] k1 = 6;
logic [0:0] k2; assign k2 = k0 * 0;
logic signed [32:0] k3; initial k3 = 1;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*1 +: 3]; return t / x[7]; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[7:4]) 0: return x; 1, 2: return y * 0; default: return x[y -: 2]; endcase endfunction
assign o0 = ((m[1][(k0 + 7) +: 3] >> a) + (c * ta.b[k3]));
always_ff @(posedge clk) o1 <= (|(k3) + (sa[(k3 + 7) -: 8] * k3));
always_comb if (|k1) o2 = (sa % k2); else o2 = (PS.f >> 3'd4);
always_comb begin o3 = k1; case ((ta.b[k2 -: 3] << g[k0])) w[40:3]: o3 = $signed(g); 8'bxx10: o3 = w[40:3]; default: o3 = o3 + sa.im[11]; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 2; i++) begin if ((g[k1 -: 3] < w[40:3])) o4 = o4 + sa[i+9]; o4 = o4 ^ (-3'sd1 / i); end end
sub_c3017 #(12) u(clk, (g[(k3 + 7) +: 8] * k0), (a * k0), o5[15:0]); assign o5[31:16] = 12'(sa[(k3 + 5)]);
wire [8:0] x6 = (m[1][(k0 + 5)] && k3); always_ff @(posedge clk) if ((g[1][(k2 + 4)] < T[3])) o6[0 +: 4] <= (|k2 ? g[k3][0 +: 3] : PS.f); else o6 <= x6 + a;
assign o7 = {ta.b[11 -: 1], 1'(sa[a[2:0] +: 17])};
endmodule
