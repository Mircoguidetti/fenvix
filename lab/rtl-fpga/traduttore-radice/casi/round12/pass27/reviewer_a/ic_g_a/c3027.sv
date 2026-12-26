//C clk=2
module sub_c3027 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c3027(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
wire [32:0] k0 = 7;
logic [0:0] k1; initial k1 = 0;
logic signed [32:0] k2; always_comb begin k2 = -1; if (z) k2 = -1; end
logic signed [2:0] k3; initial k3 = 1;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*2 +: 3]; return t * y; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[7:4]) 0: return x; 1, 2: return y / 2; default: return x[y -: 2]; endcase endfunction
assign o0 = ((PS.op === w[k2]) + (a[k1 +: 5] + ta[$clog2(200) -: 1]));
always_ff @(posedge clk) o1 <= f1((PS.f + k1), ta);
always_comb if (!(g[k0][9])) o2 = (ta[14] ^ 4'd9); else o2 = 33'(k1);
always_comb begin o3 = z; case (12'(k1)) PS[11:9]: o3 = (m[k1][1:0] * m[1][k1 -: 5]); 4'b1?0?: o3 = sa.f[(k2 + 2) +: 5]; default: o3 = o3 + PS[k2 +: 1]; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 5; i++) begin if (z) o4 = o4 + T[i%4]; o4 = o4 ^ (g[k2][k3 +: 5] * k1); end end
sub_c3027 #(8) u(clk, f1(g[1][3:2], z), (sa.f[(k0 * 4)] << T[1]), o5[15:0]); assign o5[31:16] = (k3 & c);
wire [3:0] x6 = 12'(ta.b[(k1 * 4) +: 2]); always_ff @(posedge clk) if (z) o6[0 +: 8] <= (w[40:3] && ta[k3 +: 1]); else o6 <= x6 * T[2];
assign o7 = {g[1], 1'(4'd9)};
endmodule
