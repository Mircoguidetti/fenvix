//C clk=2
module sub_c3039 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c3039(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
logic [32:0] k0; assign k0 = 3;
wire signed [32:0] k1 = 5;
logic signed [1:0] k2; always_comb begin k2 = 3; if (z) k2 = 3; end
logic signed [3:0] k3; always_comb begin k3 = 3; if (z) k3 = 3; end
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*1 +: 3]; return t / y; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[y+:2]) 0: return x; y: return y * x; default: return x[y -: 2]; endcase endfunction
assign o0 = ((sa.im[(k1 + 6) +: 17] - k1) !=? 8'b?1xx0);
always_ff @(posedge clk) o1 <= ((k0 >> k0) < (sa.im[6:5] >> ta.b[k3 +: 3]));
always_comb if (|k1) o2 = (m[a[2:0]][(k0 * 2) +: 17] & m[k1]); else o2 = (4'd9 ==? 4'b1?0?);
always_comb begin o3 = z; case (f0(9, w)) PS.f: o3 = (a[(k1 + 6)] << m[1]); $bits(sa): o3 = $bits(sa); default: o3 = o3 + 4'sd6; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 5; i++) begin if (sa[(k2 + 5) -: 3]) o4 = o4 + m[i+2]; o4 = o4 ^ (w[40:3] % i); end end
sub_c3039 #(8) u(clk, (k2 + k0), (k2 * a), o5[15:0]); assign o5[31:16] = |(k0);
wire [3:0] x6 = ((m[a[2:0]][k1 -: 1] == m[k1]) ? 4'b1x01 : k2); always_ff @(posedge clk) if (|k1) o6[0 +: 4] <= (w[8:2] + 8'h5a); else o6 <= x6 * k1;
assign o7 = {m[1][k3], 2'(g[k1][7:5])};
endmodule
