//C clk=2
module sub_c297 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c297(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
logic signed [2:0] k0; initial k0 = 6;
wire signed [2:0] k1 = -1;
logic [1:0] k2 = 0; always_ff @(posedge clk) k2 <= 0;
wire signed [32:0] k3 = 0;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*1 +: 3]; return t * 0; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[8:5]) 0: return x; 1, 2: return y * x; default: return x[y -: 2]; endcase endfunction
assign o0 = ((ta[k0 -: 5] | c) % (PS[11:9] >> ta.b[T[2] +: 5]));
always_ff @(posedge clk) o1 <= $signed(g[k1]);
always_comb if (|k3) o2 = (k2 - $bits(sa)); else o2 = (ta.b[5:2] >>> T[0]);
always_comb begin o3 = w[40:3]; case (^(m[k0][(k0 + 4) +: 5])) 4'b1?0?: o3 = (m[1][11 +: 3] * sa.im[k0 -: 8]); 8'h48: o3 = g[1][k3 -: 2]; default: o3 = o3 + g[1][(z ? 7 : 7)]; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 4; i++) begin if ((m[a[2:0]][11 -: 1] == 4'b1x01)) o4 = o4 + sa[i+9]; o4 = o4 ^ (-3'sd1 * T[i&3]); end end
sub_c297 #(5) u(clk, (m[a[2:0]] == 4'sd7), (w ^ g[(k2 + 2) +: 2]), o5[15:0]); assign o5[31:16] = $signed(sa.im[k3]);
wire [3:0] x6 = ^(k0); always_ff @(posedge clk) if ((ta.a[a[2:0] -: 17] < k0)) o6[0 +: 8] <= !(g[(k2 + 8) +: 8]); else o6 <= x6 - PS[(k1 * 5) -: 17];
assign o7 = {ta[k0 -: 1], 1'(PS[11:9])};
endmodule
