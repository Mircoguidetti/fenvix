//C clk=2
module sub_c3010 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c3010(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
logic [32:0] k0 = 2; always_ff @(posedge clk) k0 <= 2;
wire signed [2:0] k1 = 7;
logic [32:0] k2; initial k2 = 1;
wire signed [3:0] k3 = 0;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*1 +: 3]; return t * 0; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[8:5]) 0: return x; 1, 2: return y * 0; default: return x[y -: 2]; endcase endfunction
assign o0 = |((a[(k0 * 2)] - a));
always_ff @(posedge clk) o1 <= (~(PS[k0]) ==? 8'b?1xx0);
always_comb if (PS[T[3] +: 8]) o2 = f1(g[k1], g[3 +: 8]); else o2 = (ta[k1] * ta.a);
always_comb begin o3 = 2; case ((ta[3] + g[1][a[2:0] +: 1])) PS[11:9]: o3 = (m[k2] >>> g); k1: o3 = m[a[2:0]][11 -: 1]; default: o3 = o3 + sa.f[k1]; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 2; i++) begin if (m[a[2:0]][2:2]) o4 = o4 + T[i%4]; o4 = o4 ^ (k3 + k2); end end
sub_c3010 #(5) u(clk, (k3 || k2), (m[k2] === PS[(k0 * 5) -: 8]), o5[15:0]); assign o5[31:16] = (g[1][PS.f] % k1);
wire [3:0] x6 = ~(k2); always_ff @(posedge clk) if (|k0) o6[k2 +: 8] <= (2 ** k1); else o6 <= x6 * sa;
assign o7 = {ta.a[6 +: 1], 2'(k2)};
endmodule
