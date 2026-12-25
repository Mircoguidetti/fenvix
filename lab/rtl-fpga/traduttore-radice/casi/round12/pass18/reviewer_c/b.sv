//--- cast1
module t(input [3:0] a,b, input signed [3:0] s, u, output [7:0] o, p, q, r, output [4:0] v, output [15:0] w);
 assign o = 5'(a+b); assign p = 8'(a*b); assign q = int'(a+b); assign r = 8'(s+u); assign v = 5'(s-u)+a; assign w = 16'(signed'(a+b)); endmodule
//--- cast2
module t(input [3:0] a,b, input signed [3:0] s, u, output [7:0] o, p, q, r, output [4:0] v, output [15:0] w);
 assign o = signed'(a) + s; assign p = unsigned'(s) + u; assign q = $signed(a+b); assign r = {a+b} + 8'd1; assign v = $unsigned(s-u); assign w = signed'({a,b}) * 2; endmodule
//--- ctx1
module t(input [3:0] a,b, input [7:0] c, output o1,o2,o3,o4,o5, output [7:0] p, q);
 assign o1 = ~a == c; assign o2 = -a == c; assign o3 = (a+b) > c; assign o4 = (a-b) < 0; assign o5 = a - b < 1'b1; assign p = ~a & c; assign q = -(a) >> 1; endmodule
//--- ctx2
module t(input [3:0] a,b, input [2:0] n, output [7:0] p, q, r, s, output [31:0] v, output [15:0] w);
 assign p = 1'b1 << n; assign q = '1 << n; assign r = (a*b) >> 4; assign s = {1'b1 << n, a}; assign v = 2**n; assign w = 2'd2 ** n; endmodule
//--- pin1
module m(input signed [3:0] i, output signed [3:0] o, output [3:0] u); assign o = i; assign u = i; endmodule
module t(input [2:0] a, input signed [1:0] b, output [7:0] x, y, z, w); m k(.i(b), .o(x), .u(y)); m l(.i(a), .o(z), .u(w)); endmodule
//--- pin2
module m(input signed [7:0] i, output signed [7:0] o); assign o = i >>> 1; endmodule
module t(input [3:0] a, input signed [3:0] b, output [15:0] x, y, z); m k(b, x); m l(a+b, y); m n($signed(a), z); endmodule
//--- pin3
module m(input [7:0] i, output [7:0] o, output c); assign {c,o} = i + 1; endmodule
module t(input [3:0] a, input signed [3:0] b, output [15:0] x, output [3:0] h,l, output c,d); m k(b+a, x, c); m n(a-b, {h,l}, d); endmodule
//--- instarr
module m #(parameter W=2) (input [W-1:0] i, input e, output [W-1:0] o, output z); assign o = e ? ~i : i; assign z = ^i; endmodule
module t(input [7:0] a, input e, input [3:0] f, output [7:0] x, y, output [3:0] z, zz); m k[3:0](a, e, x, z); m l[0:3](a, f, y, zz); endmodule
//--- asc
module t(input [0:7] a, input [2:0] i, input [0:3] b, output [7:0] o, output [0:3] p, output [1:0] q, output r, output [0:7] s);
 assign o = a; assign p = a[2:5]; assign q = a[i[1:0] +: 2]; assign r = a[i]; assign s = {b, a[4 -: 4]}; endmodule
//--- neg
module t(input [3:-4] a, input signed [2:0] i, output [3:-4] o, output r, output [1:0] q);
 assign o = {a[-1:-4], a[3:0]}; assign r = a[i]; assign q = a[-3 +: 2]; endmodule
//--- mdim
module t(input [3:0][7:0] a, input [1:0] i, j, input [2:0] k, output [7:0] o, output [15:0] p, output [3:0] q, output [31:0] r, output b);
 assign o = a[i]; assign p = a[2:1]; assign q = a[j][k[1:0] +: 4]; assign r = {a[0], a[3:1]}; assign b = a[i][k]; endmodule
//--- mdim2
module t(input clk, input [0:3][7:0] a, input [1:0] i, input [7:0] d, output logic [0:3][7:0] o, output [15:0] p);
 always_ff @(posedge clk) begin o <= a; o[i] <= d; o[i][3:0] <= ~d[3:0]; end assign p = a[1:2]; endmodule
//--- strm
module t(input [15:0] a, input [10:0] b, output [15:0] o, p, output [10:0] q, r, output [23:0] s);
 assign o = {<<8{a}}; assign p = {<<4{a}}; assign q = {<<4{b}}; assign r = {<<{b}}; assign s = {<<8{a, a[7:0]}}; endmodule
//--- strl
module t(input [15:0] a, output logic [7:0] x, y, output logic [3:0] n, output logic [11:0] m);
 always_comb begin {<<8{x,y}} = a; {<<4{n,m}} = a; end endmodule
//--- statv
module t(input clk, input [7:0] a, output logic [7:0] y, z);
 always_comb begin automatic logic [7:0] k = a + 1; y = k ^ a; end
 always_ff @(posedge clk) begin automatic logic [7:0] k = 0; for (int i=0;i<4;i++) k = k + a[i]; z <= k; end endmodule
//--- statv2
module t(input clk, input [7:0] a, output logic [7:0] y, z);
 always_ff @(posedge clk) begin static logic [7:0] k = 5; k = k + a; z <= k; end assign y = z; endmodule
//--- statf
module t(input clk, input [7:0] a, output logic [7:0] y, z);
 function [7:0] f(input [7:0] x); reg [7:0] c; begin c = x; f = c + 1; end endfunction
 function [7:0] g(input [7:0] x); integer i; begin g = 0; for (i=0;i<8;i=i+1) g = g + x[i]; end endfunction
 assign y = f(a); assign z = g(~a) + f(3); endmodule
//--- opas
module t(input clk, input signed [7:0] a, input [2:0] n, output logic signed [7:0] x, y, output logic [7:0] z);
 always_ff @(posedge clk) begin automatic logic signed [7:0] k = a; k >>>= n; x <= k; k *= 3; k -= n; y <= k; end
 always_comb begin z = a; z[5:2] += n; z[1:0] ^= n; z[7] |= n[0]; end endmodule
//--- union
typedef union packed { logic [15:0] w; logic [1:0][7:0] b; struct packed {logic [3:0] a; logic [11:0] r;} s; } u_t;
module t(input clk, input [15:0] a, input [3:0] n, input i, output u_t o, output [7:0] y);
 always_ff @(posedge clk) begin o.w <= a; o.s.a <= n; if (i) o.b[i] <= a[7:0]; end assign y = o.b[0] + o.s.r[3:0]; endmodule
//--- cmp
module t(input [7:0] a, input signed [7:0] s, input byte b, input int unsigned k, output o1,o2,o3,o4,o5,o6,o7,o8);
 assign o1 = a == -1; assign o2 = s == -1; assign o3 = s == 8'hff; assign o4 = b < a; assign o5 = b < s; assign o6 = k > -1; assign o7 = s > k; assign o8 = a == '1; endmodule
