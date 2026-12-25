module dv(input signed [31:0] a, b, output signed [31:0] q); assign q = a / b; endmodule
module t_two(input clk, input signed [31:0] a, b, output signed [31:0] o, p); wire signed [31:0] m = 32'sh80000000, n = -1; dv u1(m, n, o); dv u2(a, b, p); endmodule
module rd(input [79:0] x, input [6:0] y, output [7:0] q); assign q = x[y +: 8]; endmodule
module t_two2(input clk, input [79:0] a, input [6:0] b, output [7:0] o, p); wire [79:0] m = '1; wire [6:0] n = 78; rd u1(m, n, o); rd u2(a, b & 7'd63, p); endmodule
module t_gen(input clk, input signed [31:0] a, output signed [31:0] o [2]); wire signed [31:0] n = -1; for (genvar i = 0; i < 2; i++) begin : g wire signed [31:0] m; if (i == 0) assign m = 32'sh80000000; else assign m = a; assign o[i] = m / n; end endmodule
module t_mul(input clk, input [1:0] p, q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[p*8 + q + r] <= d; assign o = m[q]; endmodule
module t_mul2(input clk, input [1:0] p, q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(p << 3) + q + r] <= d; assign o = m[q]; endmodule
module t_mul3(input clk, input [1:0] p, input [2:0] q, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[p*8 + q] <= d; assign o = m[q]; endmodule
module t_cond(input clk, input [1:0] p, q, r, input s, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(s ? 8 : 0) + q + r] <= d; assign o = m[q]; endmodule
module t_or(input clk, input [1:0] p, q, r, input s, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[{p, 3'b0} + q + r] <= d; assign o = m[q]; endmodule
module t_or2(input clk, input [1:0] p, q, r, input s, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[({p, 3'b0} | {3'b0, q}) | 5'(r)] <= d; assign o = m[q]; endmodule
module t_so1(input clk, input [7:0] a, b, c, output logic [7:0] y, z); logic [7:0] m [2]; always_comb begin m[0] = a; m[0] = m[0] ^ b; y = m[1]; m[1] = c; end assign z = m[0]; endmodule
module t_so2(input clk, input s, input [7:0] a, b, c, output logic [7:0] y, z); logic [7:0] m [4]; always_comb begin if (s) m[1] = a; y = m[1]; m[0] = b; m[2] = 0; m[3] = 1; m[1] = c; end assign z = m[0]; endmodule
module t_so3(input clk, input [7:0] a, b, output logic [7:0] y); logic [7:0] m [2][2]; always_comb begin m[0][0] = a; m[0][1] = m[0][0] + b; m[1][0] = m[0][1] ^ a; m[1][1] = m[1][0] + 1; end assign y = m[1][1]; endmodule
module t_mag(input clk, input [31:0] a, output logic y); logic v = 1; always_comb v = a == 32'hDEADBEEF; always_ff @(posedge clk) y <= v; endmodule
module t_st(input clk, input [15:0] a, output logic [3:0] o); logic [7:0] ok = 8'hff; always_ff @(posedge clk) ok <= a[7:0]; wire g0 = ok[0], g1 = ok[1], g2 = ok[2], g3 = ok[3], g4 = ok[4], g5 = ok[5], g6 = ok[6]; wire f0 = ^(ok + a[7:0]) | (ok[0] & ~a[0]); wire f1 = |(ok & ~a[7:0]) ^ (a[1] & a[2]); wire f2 = &(ok ^ a[7:0]) | (ok[3] & ~a[3]); wire rst_n = g0 & g1 & g2 & g3 & g4 & g5 & g6 & ~f0 & ~f1 & ~f2; always_ff @(negedge rst_n) o <= o + 1; endmodule
