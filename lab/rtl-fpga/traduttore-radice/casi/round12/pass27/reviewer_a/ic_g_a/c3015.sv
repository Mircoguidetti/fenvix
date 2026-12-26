//C clk=2
module sub_c3015 #(parameter int W=4)(input clk, input [W-1:0] i, input signed [7:0] j, output logic [15:0] o); wire [W-1:0] t = i; logic [7:0] h; always_ff @(posedge clk) h <= h + t[W-1 -: 3]; assign o = t[W-2 +: 3] + (j >>> t[1:0]) ^ h; endmodule
module c3015(input clk, input z, input signed [3:0] c, input [7:0] a, input [70:0] w, output logic [31:0] o0,o1,o2,o3,o4,o5,o6,o7);
typedef struct packed {logic [2:0] op; logic signed [4:0] im; logic [3:0] f;} s_t; typedef struct packed {s_t a; s_t b;} t_t;
s_t sa; t_t ta; assign sa = {c, a}; always_ff @(posedge clk) ta <= {w[20:5], a};
logic [7:0] m [6]; always_ff @(posedge clk) m[a[2:0]] <= w[9:2]; localparam int T [4] = '{3, 0, 7, 12}; localparam s_t PS = 12'h9C7;
logic [3:0][3:0] g; always_comb g = {c, a, c};
logic [0:0] k0; initial k0 = 7;
logic [0:0] k1 = 7; always_ff @(posedge clk) k1 <= 7;
logic [7:0] k2 = 2; always_ff @(posedge clk) k2 <= 2;
logic signed [32:0] k3; always_comb begin k3 = 3; if (z) k3 = 3; end
function automatic logic [15:0] f0(input logic signed [7:0] x, input logic [3:0] y); logic [7:0] t; t = x; for (int i = 0; i < 3; i++) t = t + x[i*4 +: 3]; return t + x[7]; endfunction
function automatic logic [9:0] f1(input logic [7:0] x, input logic [3:0] y); case (x[y+:2]) 0: return x; x[1:0]: return y * 2; default: return x[y -: 2]; endcase endfunction
assign o0 = ((k2 & w) | 8'(ta));
always_ff @(posedge clk) o1 <= ((4'd9 >= k3) === (k2 % m[1][(k0 + 4) +: 2]));
always_comb if (|k0) o2 = (w[40:3] !=? 4'b1?0?); else o2 = (sa + k3);
always_comb begin o3 = w[(k0 + 3) -: 17]; casez (12'(6)) 4'b1?0?: o3 = (c ==? 3'd2); $clog2(58): o3 = $bits(sa); default: o3 = o3 + PS; endcase end
always_comb begin o4 = 0; for (int i = 0; i < 3; i++) begin if (|k3) o4 = o4 + m[i*2]; o4 = o4 ^ (a[k1 -: 17] + i); end end
sub_c3015 #(5) u(clk, (T[0] !=? 8'b?1xx0), (k0 + T[3]), o5[15:0]); assign o5[31:16] = 33'(w[9]);
wire [3:0] x6 = (4'sd4 == k2); always_ff @(posedge clk) if ((k1 == k3)) o6[a[2:0] +: 4] <= (k1 & g[1][0 +: 1]); else o6 <= x6 * a;
assign o7 = {ta[(k0 + 5)], 2'(k1)};
endmodule
