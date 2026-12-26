module t_re(input clk, input [7:0] a, output [31:0] b, c, d, e, f, g);
  localparam int N = 1.5*3; localparam int M = 7/2.0; parameter int K = 10/4.0; localparam int R = -2.5; localparam int S = $rtoi(3.9);
  assign b = N; assign c = M + int'(2.5); assign d = K; assign e = R; assign f = S + $ceil(2.1); assign g = 32'(int'(a * 1.5));
endmodule
module t_str(input clk, input [23:0] a, output [31:0] b, c, output d, e, f);
  parameter MODE = "FAST"; localparam [47:0] L = "ab"; assign b = MODE; assign c = L[15:0] + "a"; assign d = MODE == "FAST"; assign e = a == "xyz"; assign f = "A" < "Ab";
endmodule
module t_un(input clk, input [7:0] a, output [35:0] b, c, d, e, output f);
  assign b = 'hfffffffff; assign c = ~'h0; assign d = 'hff << a[4:0]; assign e = -'d1; assign f = ~'h0 == 33'h1ffffffff;
endmodule
module inst(input [3:0] a, input signed [7:0] s, output [3:0] y, output signed [3:0] z); assign y = a + s[7:4]; assign z = s[3:0]; endmodule
module t_pt(input clk, input signed [3:0] a, input [15:0] x, output [15:0] y, output [7:0] z, w, v);
  inst i[3:0](x, a, y, ); inst j(.a(a), .s(a), .z(z), .y(w)); inst k(.a(x[7:0]), .s(a + 4'sd3), .z(), .y(v));
endmodule
module t_gate(input clk, input [3:0] a, b, output [3:0] y, z, w, output u, v, x);
  and g[3:0](y, a, b); xnor h[3:0](z, a, b, 4'b0011); nor n1(u, a[0], a[1], a[2]); nand n2(v, a[0], b[0], b[1]); xor(x, a[0], a[1], b[2]); not nn[3:0](w, a);
endmodule
primitive mux2(output y, input a, b, s); table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; 0 0 x : 0; 1 1 x : 1; endtable endprimitive
module t_udp(input clk, input [3:0] a, b, input s, output [3:0] y); mux2 m[3:0](y, a, b, s); endmodule
module t_fe(input clk, input [63:0] a, output logic [15:0] y, z, output logic [7:0] w);
  logic [7:0] m [2][4]; always_comb begin foreach (m[i,j]) m[i][j] = a[(i*4+j)*8 +: 8]; y = 0; z = 0; foreach (m[i,j]) y = y * 3 + m[i][j]; foreach (m[1][j]) z = {z[7:0], m[1][j]} ; w = 0; foreach (w[i]) w[i] = a[63-i]; end
endmodule
module t_dis(input clk, input [7:0] a, output logic [3:0] y, z);
  always_comb begin : top y = 0; begin : lp for (int i = 0; i < 8; i++) begin if (a[i]) disable lp; y = y + 1; end end z = 0; for (int i = 0; i < 8; i++) begin : bd if (a[i]) disable bd; z = z + 1; end end
endmodule
module t_ufn(input clk, input [7:0] a, output logic [7:0] y, z);
  function [7:0] f(input [7:0] x); reg [3:0] c; integer i; begin c = 0; for (i = 0; i < 8; i = i + 1) if (x[i]) c = c + 1; f = c; end endfunction
  task t(input [7:0] x, output [7:0] o); begin o = f(x) + 1; end endtask always @* begin t(a, y); z = f(y) << 2; end
endmodule
module t_strm(input clk, input [23:0] a, input [7:0] b, output logic [23:0] y, z, w, output logic [31:0] v, output logic [7:0] p, q, r);
  assign y = {<<8{a}}; assign z = {<<{a}}; assign w = {<<5{a}}; assign v = {<<4{a, b}}; assign {<<{p}} = b; assign {<<4{q}} = b; assign r = {<<3{b}};
endmodule
module t_strm2(input clk, input [23:0] a, output logic [7:0] x, y, z, output logic [31:0] w);
  always_comb begin {>>{x, y, z}} = a; w = {<<8{a}}; end
endmodule
module t_en(input clk, input [2:0] a, output logic [3:0] y, z, output [3:0] n);
  typedef enum logic [2:0] {A=1, B, C=5, D} e; e s, t; always_comb begin s = e'(a); t = s.next; y = t; z = s.prev(2); end assign n = s.num + e::last;
endmodule
module t_enx(input clk, input [2:0] a, output logic [3:0] y, z, output [3:0] n);
  typedef enum logic [2:0] {A=1, B, C=5, D} e; e s, t; always_comb begin s = e'(a); t = s.next; y = t; z = s.prev(2); end assign n = s.num + s.last;
endmodule
module t_bits(input clk, input [2:0] a, output [31:0] y, z, w);
  logic [7:2][3:0] m [5:1][2]; assign y = $bits(m) + $size(m) * 3 + $size(m, 2) * 5 + $size(m, 3) * 7; assign z = $left(m) + $right(m, 3) * 9 + $high(m) * 5 + $low(m, 3); assign w = $clog2(a + 5) + $dimensions(m) * 16 + $unpacked_dimensions(m) * 256 + $increment(m);
endmodule
module t_cnt(input clk, input [7:0] a, output [31:0] y, output b, c, d);
  assign y = $countones(a) * 2; assign b = $onehot(a); assign c = $onehot0(a); assign d = $isunknown(a);
endmodule
module t_mix(input clk, input signed [3:0] a, input [3:0] b, output [7:0] y, z, w, v, output p, q);
  assign y = b[0] ? a : 4'sd1; assign z = b[0] ? a : b; assign w = {a} + a; assign v = a[3:0] + a; assign p = a < b; assign q = a < $signed(b);
endmodule
module t_lit(input clk, input [7:0] a, output [15:0] y, z, w, v);
  assign y = a[0] ? '1 : '0; assign z = '1 >> 3; assign w = {8{a == '1}} + (a & 'h1f0); assign v = -4'd1 + 4'sb1000;
endmodule
