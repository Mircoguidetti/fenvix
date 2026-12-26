//C clk=2
module sub_c3037 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c3037(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
logic signed [2:0] k0; initial k0 = 3;
logic [32:0] k1; always_comb begin k1 = 2; if (z) k1 = 2; end
wire [1:0] k2 = 3;
wire signed [2:0] k3 = 1;
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*2 +: 3]; return t % x[7]; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[8:5]) 0: return x; 1, 2: return y * x; default: return x[y -: 2]; endcase endfunction
assign o0 = ((k2 & z) << (k0 ^ $bits(sa)));
always_ff @(posedge clk) o1 <= ((8'h60 !=? 4'b1?0?) - (|k2 ? sa.f : w[11:6]));
always_comb if (!(ta.a[PS.f +: 8])) o2 = 8'(k1); else o2 = (k2 * 4'd9);
always_comb begin o3 = k2; case ((m[a[2:0]][9 -: 3] % w[k2 -: 2])) 4'b1?0?: o3 = $signed(ta[PS.f -: 8]); 8'bxx10: o3 = k3; default: o3 = o3 + k2; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 4; i++) begin if (z) o4 = o4 + sa[i+9]; o4 = o4 ^ (ta.b[T[2]] * T[i&3]); end end
sub_c3037 #(12) u(clk, (a[0:0] >> k3), (k0 >>> 4'sd5), o5[15:0]); assign o5[31:16] = 4'(4'sd7);
wire [20:0] x6 = (2 ** k1); always_ff @(posedge clk) if (|k0) o6[a[2:0] +: 8] <= (m[1][k0] & m[k1][6 -: 3]); else o6 <= x6 - 4'sd7;
assign o7 = {sa.im[k0 +: 3], 1'(sa[14 -: 3])};
endmodule
