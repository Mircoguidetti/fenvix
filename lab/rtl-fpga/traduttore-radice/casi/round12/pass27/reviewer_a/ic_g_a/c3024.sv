//C clk=2
module sub_c3024 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c3024(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
wire [32:0] k0 = 2;
wire [0:0] k1 = 2;
wire [0:0] k2 = 2;
wire [3:0] k3 = 0;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*3 +: 3]; return t / x[7]; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[y+:2]) 0: return x; 1, 2: return y * x; default: return x[y -: 2]; endcase endfunction
assign o0 = ((sa.im[k2 -: 2] !=? 8'b?1xx0) + &(ta.a));
always_ff @(posedge clk) o1 <= f1((m[a[2:0]][k0] >>> ta.a[(k1 + 5)]), m[1][5:5]);
always_comb if (!(a)) o2 = ~(m[a[2:0]][6:6]); else o2 = (k1 + sa.im[T[2] +: 8]);
always_comb begin o3 = T[1]; case ((|k3 ? z : PS[11:9])) 8'bxx10: o3 = (a[T[3]] ^ sa.im[k2 -: 1]); g[9]: o3 = g[1][k1]; default: o3 = o3 + m[k0][0 -: 8]; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 2; i++) begin if (|k3) o4 = o4 + m[i*2]; o4 = o4 ^ (3'd4 * k1); end end
sub_c3024 #(12) u(clk, (g[6 -: 3] - ta.b[3]), (sa.im[T[3] -: 5] + sa.im[(k3 + 4) +: 1]), o5[15:0]); assign o5[31:16] = (a + k0);
wire [3:0] x6 = (ta[T[2] -: 3] << k3); always_ff @(posedge clk) if (g) o6[a[2:0] +: 8] <= (g[c +: 1] ^ m[1][k3 -: 3]); else o6 <= x6 + w;
assign o7 = {w[k2 -: 1], 2'(3'd5)};
endmodule
