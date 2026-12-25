//--- idxw
module t(input clk, input [1:0] a, b, input [7:0] d, input [31:0] w, output o, output [7:0] x, y, output [1:0] z, output [7:0] m); assign o = d[a+b]; assign x = d << (a+b); assign y = d >> (a-b); assign z = d[a+b +: 2]; assign m = w[8*(a+b) +: 8]; endmodule
//--- idxm
module t(input clk, input [1:0] a, b, input [7:0] d, input we, output [7:0] o); reg [7:0] m [0:7]; always @(posedge clk) if (we) m[a+b] <= d; assign o = m[a*b]; endmodule
//--- boolw
module t(input clk, input [3:0] a, b, output o,p,q,r,s,u, output [3:0] v, output [7:0] w); assign o = !(a+b); assign p = (a+b) && a; assign q = (a+b) ? 1'b1 : 1'b0; assign r = ^(a+b); assign s = |(a-b); assign u = &(a+b); reg [3:0] k; always @* if (a+b) k = 1; else k = 2; assign v = k; assign w = {4'b0, (a+b) >> 1} + ((a+b) >> 1); endmodule
//--- sysw
module t(input clk, input [3:0] a, b, output [7:0] x, y, z, output u, v); assign x = $clog2(a+b); assign y = $countones(a+b); assign z = $signed(a+b) + 8'sd0; assign u = $onehot(a+b); assign v = $onehot0(a-b); endmodule
//--- powx
module t(input clk, input [1:0] a, b, input [3:0] c, output [15:0] x, y, z); assign x = 2 ** (a+b); assign y = c ** (a+b); assign z = (a+b) ** 2; endmodule
//--- casew
module t(input clk, input [3:0] a, b, input signed [3:0] s, output reg [3:0] x, y, z); always @* begin case (a+b) 5'd16: x=1; 5'd3: x=2; 5'd31: x=3; default: x=0; endcase case (a+b) 4'd0: y=1; 4'd3: y=2; default: y=0; endcase case (s) 4'd15: z=1; 5'd31: z=2; -4'sd2: z=3; default: z=0; endcase end endmodule
//--- sgnel
module t(input clk, input signed [3:0] s, input [1:0] i, input we, output [7:0] x, y, z, w); reg signed [3:0] m [0:3]; always @(posedge clk) if (we) m[i] <= s; assign x = m[i]; assign y = m[i][3:0]; assign z = m[0] * m[1]; assign w = m[2] >>> 1; endmodule
//--- gensg
module t(input clk, input [7:0] a, output [7:0] x, y); parameter N = 8; genvar i; generate for (i=N-1; i>=0; i=i-1) begin: G if (i > 0) assign x[i] = a[i] ^ a[i-1]; else assign x[i] = a[i]; assign y[(i+3)%N] = a[i]; end endgenerate endmodule
//--- prmsg
module t(input clk, input [3:0] a, input signed [3:0] s, output [5:0] o); parameter P = -1; parameter signed [3:0] Q = 4'b1110; parameter [3:0] R = -2; parameter integer K = 3; assign o = {a > P, s > P, s < Q, s < R, a < K, $signed(a) < K}; endmodule
//--- dfpar
module m(input [3:0] a, output [7:0] o); parameter A = 1; parameter B = A * 2; localparam C = B + A; assign o = a * C; endmodule module t(input clk, input [3:0] a, output [7:0] x, y); m #(.A(3)) u(a, x); m v(a, y); defparam v.B = 9; endmodule
//--- tskst
module t(input clk, input [3:0] a, output reg [3:0] x, output reg [7:0] c); task inc(input [3:0] k); begin c = c + k; if (k[0]) x = c[3:0]; end endtask always @(posedge clk) begin inc(a); inc(a >> 1); end endmodule
//--- blkor
module t(input clk, input [3:0] a, output reg [3:0] x, y, z); reg [3:0] p, q; always @(posedge clk) begin p = a + 1; q <= p; x <= q; p = p ^ q; y <= p; z <= {p[1:0], q[1:0]}; end endmodule
//--- latc
module t(input clk, input en, r, input [3:0] a, output reg [3:0] x, y); always @* if (r) x = 0; else if (en) x = a; always @(posedge clk) y <= x; endmodule
//--- jk
module t(input clk, input j, k, output reg q, output nq, output reg [3:0] c, output tc); assign nq = !q; always @(posedge clk) case ({j,k}) 2'b01: q <= 0; 2'b10: q <= 1; 2'b11: q <= ~q; endcase assign tc = c == 4'd9; always @(posedge clk) if (tc) c <= 0; else if (q) c <= c + 1'b1; endmodule
//--- bcd
module t(input clk, input [7:0] b, output reg [11:0] d); integer i; always @(b) begin d = 0; for (i=7;i>=0;i=i-1) begin if (d[3:0] >= 5) d[3:0] = d[3:0] + 3; if (d[7:4] >= 5) d[7:4] = d[7:4] + 3; if (d[11:8] >= 5) d[11:8] = d[11:8] + 3; d = {d[10:0], b[i]}; end end endmodule
//--- asyld
module t(input clk, input ld, input [3:0] a, output reg [3:0] q); always @(posedge clk or posedge ld) if (ld) q <= a; else q <= q + 1; endmodule
//--- dual
module t(input clk, input [3:0] a, output [7:0] q); reg [3:0] p, n; always @(posedge clk) p <= a; always @(negedge clk) n <= p ^ a; assign q = {n, p}; endmodule
//--- shcat
module t(input clk, input [7:0] a, input [2:0] n, output [7:0] x, y, output [15:0] z); assign x = {a,a} >> n; assign y = {a,a} << n >> 8; assign z = {a << n, a >> n}; endmodule
