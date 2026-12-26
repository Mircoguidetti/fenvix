//C clk=2
module sub_c305 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c305(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
logic signed [3:0] k0; initial k0 = 0;
wire [2:0] k1 = 3;
wire signed [7:0] k2 = 3;
logic signed [7:0] k3; assign k3 = k1 & 1;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*3 +: 3]; return t + 0; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[y+:2]) 0: return x; 1, 2: return y - 0; default: return x[y -: 2]; endcase endfunction
assign o0 = ((w[PS.f +: 2] === k3) * (sa.f + w[(c + 5) +: 3]));
always_ff @(posedge clk) o1 <= (((w[14 +: 3] == k2) ? ta.b[k0 -: 3] : w[40:3]) || (m[1][3 +: 17] >>> m[k3][PS.f]));
always_comb if (z) o2 = f0(8'h2a, m[k1][k2]); else o2 = (c !=? 4'b1?0?);
always_comb begin o3 = T[1]; case ((g[1][(k2 * 3)] + PS.op)) 8'bxx10: o3 = (PS[0 +: 5] ^ k0); 8'bxx10: o3 = w[40:3]; default: o3 = o3 + z; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 4; i++) begin if (|k2) o4 = o4 + a[i*2 +: 3]; o4 = o4 ^ (a[(k3 + 1) -: 2] / k3); end end
sub_c305 #(5) u(clk, (m[1][(c + 5) -: 2] + PS[0]), (4'd9 * m[1][(k2 + 8)]), o5[15:0]); assign o5[31:16] = f1(z, k1);
wire [8:0] x6 = (k0 + a[k1]); always_ff @(posedge clk) if (sa[k0 -: 8]) o6[a[2:0] +: 4] <= (k2 + PS[(k2 * 5)]); else o6 <= x6 - 5;
assign o7 = {g[k2][(k2 + 5) -: 5], 1'(k2)};
endmodule
