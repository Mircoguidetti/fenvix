//--- to1
module t(input clk, input signed [3:0] a, output reg [7:0] y, output reg [15:0] z, output reg [7:0] w); reg [7:0] m [0:1]; task k(input signed [3:0] i, output signed [3:0] o); o = i; endtask always @(posedge clk) begin k(a, m[1]); y <= m[1]; k(a, z[11:4]); k(a, {w[3:0], w[7:4]}); end endmodule
//--- to2
module t(input clk, input signed [3:0] a, output reg [7:0] y); task k(inout signed [3:0] o); o = o + a; endtask always @(posedge clk) begin y = a; k(y); end endmodule
//--- to3
typedef struct packed {logic signed [7:0] p; logic [7:0] q;} s_t; module t(input clk, input signed [3:0] a, output logic [15:0] y); s_t s; task k(input signed [3:0] i, output signed [3:0] o); o = i; endtask always @(posedge clk) begin k(a, s.p); k(a, s.q); end assign y = s; endmodule
//--- mo1
module m(input signed [3:0] i, output signed [3:0] o); assign o = i; endmodule module t(input clk, input signed [3:0] a, output [7:0] y, output [15:0] z, output [3:0] h, l, output [7:0] x); wire [7:0] n [0:1]; m u0(a, y); m u1(a, z[11:4]); m u2(a, {h, l}); m u3(a, n[1]); assign x = n[1]; assign z[3:0] = 0; assign z[15:12] = 0; endmodule
//--- mo2
module m(input signed [3:0] i, output reg signed [3:0] o); always @* o = i; endmodule module t(input clk, input signed [3:0] a, output reg [7:0] y, output [7:0] z); wire signed [7:0] w; m u0(.i(a), .o(w)); always @(posedge clk) y <= w >>> 1; assign z = w; endmodule
//--- fo1
module t(input clk, input signed [3:0] a, output reg [7:0] y, output reg [7:0] r); function automatic signed [3:0] k(input signed [3:0] i); k = -i; endfunction always @(posedge clk) begin y <= k(a); r <= {k(a), k(a)}; end endmodule
//--- ti1
module t(input clk, input [3:0] a, input signed [3:0] s, output reg [15:0] y, z); task k(input signed [7:0] i, input [7:0] j, output [15:0] o); o = i * j; endtask always @(posedge clk) begin k(a, s, y); k(s, a, z); end endmodule
//--- rep1
module t(input clk, input [3:0] a, input [1:0] b, output reg [7:0] y, z); always @(posedge clk) begin y = 0; repeat (a + b) y = y + 1; z = 0; repeat (b * b) z = z + 1; repeat (a - 4'd3) z = z + 2; end endmodule
//--- rep2
module t(input clk, input signed [3:0] a, input [1:0] b, output reg [7:0] y); always @(posedge clk) begin y = 0; repeat (a) y = y + 1; end endmodule
//--- rep3
module t(input clk, input [3:0] a, input [1:0] b, output reg [7:0] y); always @(posedge clk) begin y = 0; repeat (a[1:0]+b) y = y + 1; repeat ({a[0],b}) y = y + 1; repeat (a << 1) y = y + 1; repeat (-b) y = y + 1; repeat (~b) y = y + 1; end endmodule
//--- rep4
module t(input clk, input [3:0] a, input [1:0] b, output reg [7:0] y); always @(posedge clk) begin y = 0; repeat (a[0] ? b + 2'd1 : a[2:1]) y = y + 1; end endmodule
