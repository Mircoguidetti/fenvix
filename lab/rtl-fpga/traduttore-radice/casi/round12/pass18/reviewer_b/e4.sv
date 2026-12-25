interface ch #(parameter W = 4)(); logic [W-1:0] d; logic v; localparam int L = W * 2; modport o(output d, v); modport i(input d, v); modport px(input v, d); endinterface
module snd #(parameter int K = 0)(ch.o c, input [7:0] a); assign c.d = a + K; assign c.v = ^a; endmodule
module rcv(ch.i c, output [7:0] y); assign y = {c.v, $bits(c.d) == 6, c.d}; endmodule
module arb(ch.i c [3], output [17:0] y); for (genvar i = 0; i < 3; i++) assign y[6*i +: 6] = c[i].d; endmodule
module pxm(ch.px c, output [6:0] y); assign y = {c.v, c.d}; endmodule
module bnd(input [7:0] a, output logic [7:0] s); assign s = a ^ 8'h3c; endmodule
module hst(input [7:0] a, output [7:0] y); logic [7:0] t; assign y = t; endmodule
module drv(input [7:0] a, output [7:0] t); assign t = a + 7; endmodule
bind hst drv dd(.a(a), .t(t));
module awr #(parameter int N = 4, parameter logic [7:0] INI [N] = '{default: 8'd9})(input [7:0] a [N-1:0], input [1:0] i, output [7:0] y, output [7:0] z, output [7:0] o [0:N-1]); assign y = a[i]; assign z = INI[i]; assign o = a; endmodule
module t_e4(input clk, input [3:0] a, b, input signed [3:0] s, input [7:0] c, d, input [15:0] x, input [31:0] w, input [2:0] n, input [1:0] m, output logic [63:0] bad);
 typedef logic [7:0] a4_t [4]; typedef logic [7:0] r4_t [3:0]; a4_t p, q, r; r4_t u, v; logic [7:0] g [0:1][3:0]; logic [7:0] h [1:0][0:3];
 assign p = '{c, d, x[7:0], x[15:8]}; assign q = '{w[7:0], w[15:8], w[23:16], w[31:24]}; assign r = m[0] ? p : q; assign u = m[0] ? p : q; assign v = '{3: c, 1: d, default: 8'd7}; assign g = '{p, q}; assign h = g;
 function automatic a4_t inc(input a4_t z, input logic [7:0] k); foreach (z[i]) inc[i] = z[i] + k * i; endfunction a4_t iq; assign iq = inc(p, d); r4_t ir; assign ir = inc(p, d);
 ch #(.W(6)) cc[3](); snd #(5) s0(cc[0].o, c); snd #(6) s1(cc[1], d); snd #(.K(7)) s2(.c(cc[2]), .a(8'(a))); wire [7:0] ry; rcv rc(cc[1], ry); wire [17:0] ay; arb ab(cc, ay); wire [6:0] xy; pxm px(cc[2], xy);
 wire [7:0] by; hst hh(c, by); wire [7:0] wy, wz; wire [7:0] wo [4]; awr aw(.a(p), .i(m), .y(wy), .z(wz), .o(wo)); wire [7:0] wy2, wz2; wire [7:0] wo2 [3:0]; awr #(.INI('{1, 2, 3, 4})) aw2(.a(u), .i(m), .y(wy2), .z(wz2), .o(wo2));
 wire [7:0] sl [2]; assign sl = p[1:2]; wire [7:0] pm [4]; assign pm = '{p[3], p[2], p[1], p[0]};
 always_comb begin bad = 0;
  for (int i = 0; i < 4; i++) begin logic [7:0] pi, qi; pi = i == 0 ? c : i == 1 ? d : i == 2 ? x[7:0] : x[15:8]; qi = 8'(w >> (8 * i));
   if (r[i] != (m[0] ? pi : qi)) bad[0] = 1; if (u[3 - i] != (m[0] ? pi : qi)) bad[1] = 1; if (g[0][3 - i] != pi || g[1][3 - i] != qi) bad[2] = 1; if (h[1][i] != pi || h[0][i] != qi) bad[3] = 1; if (iq[i] != 8'(pi + d * i) || ir[3 - i] != 8'(pi + d * i)) bad[4] = 1; if (wo[i] != pi) bad[5] = 1; if (wo2[3 - i] != (m[0] ? pi : qi)) bad[6] = 1; if (pm[3 - i] != pi) bad[7] = 1; if (i == 3 - m && wy != pi) bad[8] = 1; if (i == 3 - m && wy2 != (m[0] ? pi : qi)) bad[9] = 1; end
  bad[10] = v[3] != c || v[2] != 7 || v[1] != d || v[0] != 7; bad[11] = wz != 9 || wz2 != 8'(m) + 1; bad[12] = ay != {6'(a + 7), 6'(d + 6), 6'(c + 5)}; bad[13] = ry != {^d, 1'b1, 6'(d + 6)}; bad[14] = xy != {^a, 6'(a + 7)}; bad[15] = by != 8'(c + 7); bad[16] = cc[0].L != 12; bad[17] = sl[0] != d || sl[1] != x[7:0];
  begin a4_t t; t = p; t[1:2] = q[2:3]; bad[18] = t[0] != c || t[1] != w[23:16] || t[2] != w[31:24] || t[3] != x[15:8]; t[m] = q[m]; bad[19] = t[m] != 8'(w >> (8 * m)); end
  begin logic [7:0] t [2][4]; t = '{default: '{0: c, default: d}}; bad[20] = t[1][0] != c || t[1][3] != d || t[0][2] != d; t[1] = p; t[0] = t[1]; bad[21] = t[0] != p; t[m[0]][m] = 8'h12; bad[22] = t[m[0]][m] != 8'h12 || t[~m[0]] != p; end
  begin logic [0:2][3:0] t; t = 12'h123; t[1] = a; bad[23] = t != {4'h1, a, 4'h3}; t[2][1:0] = 2'b11; bad[24] = t != {4'h1, a, 4'h3}; t[0 +: 2] = {b, a}; bad[25] = t != {b, a, 4'h3}; foreach (t[i]) t[i] = i; bad[26] = t != 12'h012; end
  begin logic [1:0][2:0][3:0] t; t = 24'(w); bad[27] = t[1][2] != w[23:20] || t[m[0]][1] != 4'(w >> (12 * m[0] + 4)) || t[0][2:1] != w[11:4] || t[1] != w[23:12]; end
  bad[28] = p != q && p == q; bad[29] = (p == '{c, d, x[7:0], x[15:8]}) != 1; bad[30] = $size(h) != 2 || $size(h[0]) != 4 || $left(h, 2) != 0 || $right(g, 2) != 0 || $dimensions(g) != 3 || $unpacked_dimensions(g) != 2 || $bits(g) != 64;
  begin logic [7:0] k; k = 0; for (int i = $low(g, 2); i <= $high(g, 2); i++) k += g[0][i]; bad[31] = k != 8'(c + d + x[7:0] + x[15:8]); end
  casez (c) 4'b1???: bad[32] = !(c[7:4] == 0 && c[3]); 8'sb1???_????: bad[32] = !c[7]; default: bad[32] = c[7] || c[7:3] == 1; endcase bad[33] = (c ==? 4'b1??0) != (c[7:4] == 0 && c[3] && !c[0]); bad[34] = (s ==? 4'sb1??0) != (s[3] & ~s[0]); 
  bad[35] = (s inside {-1, [3:$]}) != (s == -1 || s >= 3); bad[36] = (s inside {[$:-2]}) != (s <= -2); bad[37] = ($signed(c) inside {[-100:100]}) != ($signed(c) >= -100 && $signed(c) <= 100);
  begin int i; i = 2; bad[38] = {i++, i++} != {32'd2, 32'd3} && 0; i = 5; i -= 7; bad[39] = i / 2 != -1 || i % 3 != -2 || (i >>> 1) != -1 || (i >> 1) != 32'h7fffffff; end
  begin integer k; reg [3:0] z; z = 0; for (k = 3; k >= 0; k = k - 1) z = {z[2:0], a[k]}; bad[40] = z != a || k != -1; end begin logic [2:0] k; int cnt; cnt = 0; for (k = 0; k < 7; k++) cnt++; bad[41] = cnt != 7; end
 end
endmodule
