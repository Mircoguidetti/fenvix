package pk; typedef enum logic [2:0] {IDLE, RUN = 3'd3, WAITS, DONE} e_t; typedef struct packed { e_t e; logic [4:0] n; } hd_t; typedef union packed { logic [7:0] raw; hd_t h; logic [1:0][3:0] nib; } un_t;
 localparam hd_t H0 = '{e: RUN, n: 5'd9}; localparam logic [7:0] TB [4] = '{8'h11, 8'h22, 8'h33, 8'h44}; localparam int IA [0:3] = '{3{7}, 1} ;
endpackage
module inner #(parameter int W = 4)(input [W-1:0] a, input en, output [W-1:0] y); assign y = en ? a : '0; endmodule
module arr(input logic [7:0] a [0:3], output logic [7:0] b [3:0]); assign b = a; endmodule
module arr2(input logic [7:0] a [4], output logic [7:0] y0, y3); assign y0 = a[0]; assign y3 = a[3]; endmodule
module sgo(input [3:0] a, output signed [3:0] y); assign y = a; endmodule
module bid(input en, input [3:0] a, output tri [3:0] y); assign y = en ? a : 4'bz; endmodule
module dflt(input [3:0] a = 4'd6, output [3:0] y); assign y = a; endmodule
module t_e2 import pk::*; (input clk, input [3:0] a, b, input signed [3:0] s, input [7:0] c, d, input [15:0] x, input [31:0] w, input [2:0] n, input [1:0] m, output logic [63:0] bad, output logic [31:0] bad2);
  logic [0:7] up; assign up = c; logic [15:8] hi; assign hi = c; logic [8:15] uh; assign uh = c; logic [4:-3] neg; assign neg = c;
  logic [0:3][7:0] pu; assign pu = w; logic [3:0][0:7] pv; assign pv = w; logic [1:4][3:0][1:0] p3; assign p3 = w;
  logic [7:0] ua [0:3]; logic [7:0] ub [3:0]; logic [7:0] uc [1:4]; logic [7:0] ud [2][4]; wire [7:0] ue [3:0]; wire [7:0] y0, y3, y0b, y3b;
  assign ua[0] = c, ua[1] = d, ua[2] = x[7:0], ua[3] = x[15:8]; assign ub = ua; assign uc = ub; assign ud[0] = ua; assign ud[1] = ub; arr ar(.a(ua), .b(ue)); arr2 a2(.a(ua), .y0(y0), .y3(y3)); arr2 a3(.a(ub), .y0(y0b), .y3(y3b));
  wire [15:0] iy; inner #(4) in[3:0](.a(x), .en(a), .y(iy)); wire [15:0] iy2; inner #(4) in2[0:3](.a(x), .en(a), .y(iy2)); wire [15:0] iy3; inner #(4) in3[3:0](.a(b), .en(m[0]), .y(iy3));
  wire [7:0] so; sgo sg(.a(a), .y(so)); wire signed [7:0] so2; sgo sg2(.a(a), .y(so2));
  tri [3:0] bus; bid b1(m == 0, a, bus); bid b2(m == 1, b, bus); bid b3(m == 2, c[3:0], bus); pulldown pd[3:0](bus);
  wire [3:0] dy; dflt df(.y(dy));
  un_t un; assign un.raw = c; e_t en; assign en = RUN;
  function [3:0] stat(input [1:0] q); case (q) 0: stat = 5; 1: stat = 9; default: stat = 0; endcase endfunction
  function automatic int cnt(input logic [7:0] v); cnt = 0; for (int i = 0; i < 8; i++) cnt += v[i]; endfunction
  function automatic logic [2:0] ffs(input logic [7:0] v); for (int i = 0; i < 8; i++) if (v[i]) return i; return 0; endfunction
  function automatic logic [7:0] rev(input logic [7:0] v); foreach (v[i]) rev[7 - i] = v[i]; endfunction
  function automatic void two(input [3:0] p, output [7:0] q, inout [7:0] r); q = p + 1; r = r ^ q; endfunction
  wire [7:0] rv = {c[0], c[1], c[2], c[3], c[4], c[5], c[6], c[7]};
  always_comb begin
    bad = 0; bad2 = 0;
    bad[0] = up[0] != c[7]; bad[1] = up[n] != c[7 - n]; bad[2] = up[2:5] != c[5:2]; bad[3] = up[m +: 3] != 3'(c >> (5 - m)); bad[4] = up[5 -: 3] != c[4:2];
    if (n >= 2) bad[5] = up[n -: 3] != 3'(c >> (7 - n));
    bad[6] = hi[8 + n] != c[n]; bad[7] = hi[m + 8 +: 4] != 4'(c >> m); bad[8] = hi[15 - m -: 4] != 4'(c >> (4 - m));
    bad[9] = uh[8 + n] != c[7 - n]; bad[10] = uh[m + 8 +: 4] != 4'(c >> (4 - m)); bad[11] = neg[-3] != c[0]; bad[12] = neg[$signed({1'b0, n}) - 3] != c[n]; bad[13] = neg[$signed({1'b0, m}) - 3 +: 4] != 4'(c >> m);
    bad[14] = pu[0] != w[31:24]; bad[15] = pu[m] != 8'(w >> (8 * (3 - m))); bad[16] = pu[1:2] != w[23:8]; bad[17] = pu[m][n] != 1'(w >> (8 * (3 - m) + n)); bad[18] = pu[m][n[1:0] +: 3] != 3'(w >> (8 * (3 - m) + n[1:0]));
    bad[19] = pv[m][n] != 1'(w >> (8 * m + 7 - n)); bad[20] = pv[m][1:3] != 3'(w >> (8 * m + 4)); bad[21] = pv[m][m +: 2] != 2'(w >> (8 * m + 6 - m));
    bad[22] = p3[m + 3'd1][b[1:0]][b[2]] != 1'(w >> (8 * (3 - m) + 2 * b[1:0] + b[2])); bad[23] = p3[2][3:2] != w[23:20]; bad[24] = pu[0 +: 2] != w[31:16]; bad[25] = pv[1 +: 2] != w[23:8];
    bad[26] = ub[3] != c || ub[0] != x[15:8]; bad[27] = uc[1] != c || uc[4] != x[15:8]; bad[28] = ud[1][0] != c || ud[0][3] != x[15:8]; bad[29] = ue[3] != c || ue[0] != x[15:8]; bad[30] = y0 != c || y3 != x[15:8]; bad[31] = y0b != c || y3b != x[15:8];
    for (int i = 0; i < 4; i++) begin if (iy[4*i +: 4] != (a[i] ? x[4*i +: 4] : 4'd0)) bad[32] = 1; if (iy2[4*i +: 4] != (a[i] ? x[4*i +: 4] : 4'd0)) bad[33] = 1; end
    bad[34] = iy3 != (m[0] ? {4{b}} : 16'd0); bad[35] = so != {{4{a[3]}}, a}; bad[36] = so2 != {{4{a[3]}}, a};
    bad[37] = bus != (m == 0 ? a : m == 1 ? b : m == 2 ? c[3:0] : 4'd0); bad[38] = dy != 6;
    bad[39] = un.h.e != c[7:5] || un.nib[1] != c[7:4]; bad[40] = en.next() != 3'd4 || H0 != 8'h69; bad[41] = TB[m] != 8'h11 * (8'(m) + 1); bad[42] = IA[0] != 7 || IA[3] != 1;
    bad[43] = stat(m) != (m == 0 ? 5 : m == 1 ? 9 : 0); bad[44] = cnt(c) != $countones(c); bad[45] = rev(c) != rv; bad[46] = 8'({<<{c}}) != rv; bad[47] = 16'({<<4{x}}) != {x[3:0], x[7:4], x[11:8], x[15:12]};
    bad[48] = 32'({<<8{w}}) != {w[7:0], w[15:8], w[23:16], w[31:24]}; begin logic [15:0] q; {<<8{q}} = x; bad[49] = q != {x[7:0], x[15:8]}; end
    begin logic [7:0] q, r; r = d; two(a, q, r); bad[50] = q != 8'(a) + 1 || r != (d ^ (8'(a) + 8'd1)); end
    begin logic [7:0] q; q = c; q[n] = ~q[n]; q[m +: 2] += 2'd1; bad[51] = q != (((c ^ (8'd1 << n)) & ~(8'd3 << m)) | (8'(2'(((c ^ (8'd1 << n)) >> m) + 1)) << m)); end
    begin logic [3:0] p, q; logic k; {k, p, q} = c + d; bad[52] = {k, p, q} != 9'(c) + 9'(d); end
    begin logic [7:0] q [4]; q = '{default: c}; q[m] = d; bad[53] = q[0] != (m == 0 ? d : c) || q[3] != (m == 3 ? d : c); end
    begin logic [7:0] q [4]; q = '{0: c, 2: d, default: 8'h5}; bad[54] = q[0] != c || q[1] != 5 || q[2] != d; end
    begin hd_t h;  h = '{n: a, e: DONE}; bad[56] = h != {3'd5, 1'b0, a}; end
    begin logic [3:0][7:0] q; q = '{c, d, 8'(a), 8'(b)}; bad[57] = q != {c, d, 4'b0, a, 4'b0, b}; q[2:1] = {q[1], q[2]}; bad[58] = q != {c, 4'b0, a, d, 4'b0, b}; end
    begin logic [7:0] q; q = 0; for (int i = 7; i >= 0; i--) begin if (c[i]) continue; if (i == a[2:0]) break; q[i] = 1; end bad[59] = 0; for (int i = 0; i < 8; i++) if (q[i] != (!c[i] && !(!c[a[2:0]] && i <= a[2:0]))) bad[59] = 1; end
    casez (c) 8'b1???????: bad[60] = !c[7]; 8'b01??_???1: bad[60] = c[7:6] != 1 || !c[0]; 8'b?0??????: bad[60] = c[7:6] != 0; default: bad[60] = c[7:6] != 1 || c[0]; endcase
    unique case (1'b1) c[0]: bad[61] = !c[0]; !c[0] && c[1]: bad[61] = c[1:0] != 2; default: bad[61] = c[1:0] != 0; endcase
    begin int unsigned u; u = a; u -= b; bad[62] = (u > 100) != (a < b); end begin automatic byte q = c; q++; bad[63] = (q > 0) != (8'(c + 8'd1) != 0 && 8'(c + 8'd1) < 8'd128); end
    begin logic [7:0] q; q = c; q = q++ ; end
    bad2[0] = $clog2(5) != 3 || $clog2(1) != 0 || $bits(hd_t) != 8 || $size(ud) != 2 || $size(ud, 2) != 4 || $left(up) != 0 || $right(hi) != 8 || $high(uc) != 4 || $low(neg) != -3 || $increment(up) != -1;
    bad2[1] = $onehot(a) != (a == 1 || a == 2 || a == 4 || a == 8); bad2[2] = $onehot0(a) != (a == 0 || a == 1 || a == 2 || a == 4 || a == 8);
    begin logic [2:0] q; q = ffs(c); bad2[3] = c != 0 && !(c[q] && (c & (8'(1 << q) - 8'd1)) == 0); end
    begin logic [8*3-1:0] str; str = "AB"; bad2[4] = str != 24'h004142; end
    begin logic [3:0] q; q = '{a[0], a[1], a[2], a[3]}; bad2[5] = q != {a[0], a[1], a[2], a[3]}; end
    begin logic [15:0] q; q = x; q[15:8] = q[7:0]; q[7:0] = q[15:8] + 1; bad2[6] = q != {x[7:0], 8'(x[7:0] + 8'd1)}; end
    begin logic [7:0] q; if (m == 0) q = 1; else if (m == 1) q = 2; else q = 3; bad2[7] = q != (m == 0 ? 1 : m == 1 ? 2 : 3); end
    begin e_t z; z = e_t'(c[2:0]); bad2[8] = z != c[2:0]; end
    bad2[9] = (s inside {[-3:3]}) != (s >= -3 && s <= 3); bad2[10] = (s inside {4'd15}) != (s == 4'd15); bad2[11] = (c ==? 8'b1??0_1?01) != ({c[7], c[4:3], c[1:0]} == 5'b10101 ) ;
    bad2[12] = ua[1:2] != ub[2:1]; bad2[13] = ua != ub; bad2[14] = (ua == uc) != 1;
    begin logic [7:0] q[4]; q[0:1] = ua[2:3]; q[2:3] = ub[3:2]; bad2[15] = q[0] != x[7:0] || q[1] != x[15:8] || q[2] != c || q[3] != d; end
  end
endmodule
