//C clk=2
module sub_c3002 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c3002(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
logic [1:0] k0; always_ff @(posedge clk) if (k0 != k0) k0 <= a;
logic [32:0] k1; initial k1 = 0;
logic [32:0] k2 = 3; always_ff @(posedge clk) k2 <= 3;
logic [1:0] k3; always_comb begin k3 = 1; if (z) k3 = 1; end
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*3 +: 3]; return t + 0; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[y+:2]) 0: return x; 1, 2: return y - 2; default: return x[y -: 2]; endcase endfunction
assign o0 = ((w[k0 -: 1] - k0) || (PS[11:9] !=? 3'd2));
always_ff @(posedge clk) o1 <= ($signed(sa[3 +: 2]) ==? 4'b1?0?);
always_comb if ((m[1][11:5] < $clog2(66))) o2 = (|k1 ? PS[(k1 + 4)] : g[k1][8:2]); else o2 = (k2 & k2);
always_comb begin o3 = $bits(sa); casez ((|k0 ? k2 : k3)) k2: o3 = (k3 === g); 3'd7: o3 = m[1][(k3 + 5) +: 1]; default: o3 = o3 + k0; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 5; i++) begin if (|k2) o4 = o4 + sa[i+9]; o4 = o4 ^ (m[k0][(c + 5) +: 8] * T[i&3]); end end
sub_c3002 #(8) u(clk, f0(k2, 4'sd4), (g[k1][(k3 * 4) -: 2] | ta.a), o5[15:0]); assign o5[31:16] = (k0 || ta.a);
wire [3:0] x6 = !(k3); always_ff @(posedge clk) if (z) o6[k1 +: 4] <= (k2 ^ ta[(z ? 7 : 7)]); else o6 <= x6 * PS[(k2 + 6)];
assign o7 = {m[1][(k3 + 4)], 1'(k3)};
endmodule
