//C clk=2
module sub_c2 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c2(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
logic [3:0] k0 = -1; always_ff @(posedge clk) k0 <= -1;
logic signed [3:0] k1; always_ff @(posedge clk) if (k1 != k1) k1 <= a;
logic [7:0] k2; always_ff @(posedge clk) if (k2 != k2) k2 <= a;
wire signed [1:0] k3 = 5;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*2 +: 3]; return t + x[7]; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[8:5]) 0: return x; y: return y - x; default: return x[y -: 2]; endcase endfunction
assign o0 = ((8'h0 + a) << ^(-3'sd1));
always_ff @(posedge clk) o1 <= 12'((2 ** k3));
always_comb if (ta.b) o2 = (z ? k2 : k3); else o2 = (PS[k3 +: 17] + m[a[2:0]][T[3] -: 3]);
always_comb begin o3 = k3; casez ((z * m[k0][(k0 * 4) -: 5])) k3: o3 = ($clog2(15) + m[1][2:0]); 8'bxx10: o3 = k1; default: o3 = o3 + k2; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 4; i++) begin if (|k2) o4 = o4 + g[i]; o4 = o4 ^ (w[40:3] * T[i&3]); end end
sub_c2 #(8) u(clk, (ta.b[k3] * $clog2(64)), (k2 + ta.b[(c + 5) +: 2]), o5[15:0]); assign o5[31:16] = (k2 + k1);
wire [20:0] x6 = (m[1][3] !=? 4'b1?0?); always_ff @(posedge clk) if (|k2) o6[0 +: 8] <= (PS[k2 -: 5] - w[40:3]); else o6 <= x6 % k3;
assign o7 = {ta, 2'(sa)};
endmodule
