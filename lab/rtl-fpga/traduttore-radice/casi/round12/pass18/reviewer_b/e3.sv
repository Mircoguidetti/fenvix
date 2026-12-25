`define MX(a, b) ((a) > (b) ? (a) : (b))
`define CAT(x, y) x``y
package pq; localparam int unsigned N = 5; typedef struct packed { logic [3:0] op; logic signed [3:0] im; } ins_t; typedef enum logic signed [2:0] { NEG = -2, ZR = 0, PS } sg_t; typedef enum logic [3:0] { A[4], B = 9, C } en_t;
 function automatic ins_t mk(input logic [3:0] o = 4'd3, input logic signed [3:0] i = -1); return '{op: o, im: i}; endfunction
 function automatic logic [7:0] sx(input ins_t x); return x.im; endfunction
 localparam ins_t TB [2:0] = '{'{4'd1, 4'sd1}, '{4'd2, -4'sd2}, '{4'd3, 4'sd3}}; localparam logic [3:0] M2 [2][3] = '{'{1, 2, 3}, '{4, 5, 6}};
 localparam real F = 2.5; localparam int RI = int'(F * 3); localparam int R2 = F; localparam int R3 = $rtoi(F * 3.0); localparam int R4 = int'(-2.5); localparam string S = "ABC";
endpackage
interface bif(input logic clk); logic v, r; logic [7:0] d; modport m(output v, d, input r, import fire); modport s(input v, d, output r, import fire); function automatic logic fire(); return v & r; endfunction endinterface
module prod(bif.m b, input [7:0] x, output f); assign b.v = x[0]; assign b.d = x; assign f = b.fire(); endmodule
module cons(bif.s b, input rr, output [7:0] y); assign b.r = rr; assign y = b.fire() ? b.d : 0; endmodule
module pt #(parameter type T = logic [3:0], parameter int A [3] = '{1, 2, 3}, parameter pq::ins_t I = '0)(input T x, output [31:0] w, output T y, output [7:0] z); assign w = $bits(T) + A[1]; assign y = x + 1; assign z = I; endmodule
module gsh #(parameter int K = 0)(input [7:0] a, output [7:0] y); logic [7:0] t; assign t = a; if (K > 2) begin : g logic [7:0] t; assign t = a + K; assign y = t; end else begin : g assign y = t ^ K; end endmodule
module nam(input a, b, output y, z); assign y = a & ~b; assign z = a | b; endmodule
module orev(output logic [7:0] o [2], input [7:0] a); assign o[0] = a; assign o[1] = ~a; endmodule
module t_e3 import pq::*; (input clk, input [3:0] a, b, input signed [3:0] s, input [7:0] c, d, input [15:0] x, input [31:0] w, input [2:0] n, input [1:0] m, output logic [63:0] bad, output logic [31:0] bad2);
  ins_t i1; assign i1 = c; bif bb(clk); wire f1; wire [7:0] cy; prod pr(.b(bb), .x(c), .f(f1)); cons co(.b(bb.s), .rr(d[0]), .y(cy));
  wire [31:0] pw; wire [6:0] py; wire [7:0] pz; pt #(.T(logic [6:0]), .A('{4, 5, 6}), .I('{4'd7, -4'sd3})) pp(.x(c[6:0]), .w(pw), .y(py), .z(pz));
  wire [7:0] gy [4]; for (genvar g = 0; g < 4; g++) begin : gl gsh #(g + 1) u(.a(c), .y(gy[g])); function automatic [7:0] fg(input [7:0] q); return q + g; endfunction logic [7:0] t; assign t = fg(d); task automatic tk(output [7:0] o); o = t * g; endtask logic [7:0] u2; always_comb tk(u2); end
  wire ny, nz; wire na = c[0], nb = c[1]; nam nm(.y(ny), .a(na), .z(nz), .b(nb)); wire y, z; if (1) begin : dn wire a = c[2], b = c[3]; nam nm2(.*, .y(y), .z(z)); end
  wire [7:0] oo [2]; orev orr(.o(oo), .a(c)); wire [1:0][7:0] op; orev orr2(.o('{op[1], op[0]}), .a(d));
  sg_t sg; assign sg = sg_t'(c[2:0]); en_t e4; assign e4 = c[0] ? A2 : C; wire [7:0] al1; wire [7:0] al2; alias al1 = al2; assign al1 = c ^ d; wire [1:0] tt = 3;
  localparam [35:0] BG = 'hF_FFFF_FFFF; localparam logic [7:0] XP = 8'b10?1_1??0; let mx(p, q) = p > q ? p : q; logic [7:0] ab_cd; assign `CAT(ab, _cd) = c;
  function logic [7:0] st2(input [7:0] q, r = 8'd5); st2 = q - r; endfunction
  function automatic int gcd(int p, int q); while (q != 0) begin int t; t = p % q; p = q; q = t; end return p; endfunction localparam int G = gcd(48, 18);
  function automatic logic [3:0] prio(input logic [7:0] v); for (int i = 7, k = 0; i >= 0; i--, k++) if (v[i]) return k; return 8; endfunction
  always_comb begin
    bad = 0; bad2 = 0;
    bad[0] = `MX(a, b) != (a > b ? a : b); bad[1] = mk() != 8'h3f; bad[2] = mk(.i(s)) != {4'd3, s}; bad[3] = sx(i1) != {{4{c[3]}}, c[3:0]}; bad[4] = TB[2] != 8'h11 || TB[0] != 8'h33 || TB[1] != 8'h2e; bad[5] = M2[1][0] != 4 || M2[0][2] != 3 || M2[m[0]][1] != (m[0] ? 5 : 2);
    bad[6] = RI != 8 || R2 != 3 || R3 != 7 || R4 != -3; bad[7] = S != "ABC" || S[1] != "B" || S.len() != 3; bad[8] = f1 != (c[0] & d[0]) || cy != (c[0] & d[0] ? c : 0); bad[9] = pw != 12 || py != 7'(c[6:0] + 1) || pz != 8'h7d;
    bad[10] = gy[0] != (c ^ 1) || gy[1] != (c ^ 2) || gy[2] != 8'(c + 3) || gy[3] != 8'(c + 4); bad[11] = gl[2].t != 8'(d + 2) || gl[3].u2 != 8'(3 * (d + 3)); bad[12] = ny != (c[0] & ~c[1]) || nz != |c[1:0] || y != (c[2] & ~c[3]) || z != |c[3:2];
    bad[13] = oo[0] != c || oo[1] != ~c || op != {d, ~d}; bad[14] = (sg < 0) != c[2]; bad[15] = (sg == NEG) != (c[2:0] == 6); bad[16] = sg.next() != (c[2:0] == 6 ? 0 : c[2:0] == 0 ? 1 : c[2:0] == 1 ? 6 : sg.next()); bad[17] = e4 != (c[0] ? 2 : 10);
    bad[18] = al2 != (c ^ d) || tt != 3; bad[19] = BG != 36'hf_ffff_ffff; bad[20] = (c ==? 8'b10?1_1??0) != (c[7:6] == 2 && c[4:3] == 3 && !c[0]); bad[21] = mx(a, b) != (a > b ? a : b); bad[22] = ab_cd != c; bad[23] = st2(c) != 8'(c - 5) || st2(.r(d), .q(c)) != 8'(c - d); bad[24] = G != 6;
    begin logic [3:0] k; k = 8; for (int i = 0; i < 8; i++) if (c[i]) k = 7 - i; bad[25] = prio(c) != k; end
    begin logic [3:0] j; j = 0; do begin j++; end while (j < a && j < 9); bad[26] = j != (a <= 1 ? 1 : a >= 9 ? 9 : a); end
    begin logic [7:0] q; q = 0; repeat (a) q += 3; bad[27] = q != 8'(3 * a); end
    begin logic [7:0] q [2][3]; logic [7:0] sm; foreach (q[i, j]) q[i][j] = c + 8'(i * 3 + j); sm = 0; foreach (q[i]) foreach (q[i][j]) sm ^= q[i][j]; bad[28] = sm != (c ^ 8'(c + 1) ^ 8'(c + 2) ^ 8'(c + 3) ^ 8'(c + 4) ^ 8'(c + 5)); end
    begin logic [3:0][7:0] q; q = w; foreach (q[i]) q[i] = q[i] + i; bad[29] = q != {8'(w[31:24] + 3), 8'(w[23:16] + 2), 8'(w[15:8] + 1), w[7:0]}; end
    begin ins_t q; q = c; q.im++; q.op -= 1; bad[30] = q != {4'(c[7:4] - 1), 4'(c[3:0] + 1)}; q.op[1:0] = 2'd2; bad[31] = q.op != {2'(4'(c[7:4] - 1) >> 2), 2'd2}; end
    begin logic [7:0] q [2]; {q[0], q[1]} = x; bad[32] = q[0] != x[15:8];  end
    begin logic [3:0] p; logic [7:0] q; logic [3:0] r; {>>{p, q, r}} = x; bad[34] = {p, q, r} != x; {<<4{p, q, r}} = x; bad[35] = {p, q, r} != {x[3:0], x[7:4], x[11:8], x[15:12]}; end
    begin logic [15:0] q; q = {<<3{x}}; bad[36] = q != {x[2:0], x[5:3], x[8:6], x[11:9], x[14:12], x[15]}; q = {<<{a, c[3:0], d}}; bad[37] = q != {d[0], d[1], d[2], d[3], d[4], d[5], d[6], d[7], c[0], c[1], c[2], c[3], a[0], a[1], a[2], a[3]}; end
    begin logic [15:0] q; q = {<<8{c}}; bad[38] = q != {c, 8'h0}; q = {>>{c, a}}; bad[39] = q != {c, a, 4'h0}; end
    case (s) inside [-4'sd8:-4'sd3]: bad[40] = !(s <= -3); [-2:2], 5: bad[40] = !(s >= -2 && s <= 2 || s == 5); default: bad[40] = !(s == 3 || s == 4 || s > 5); endcase
    case (c[1:0]) 2'b0?: bad[41] = 0; 2'd2: bad[41] = c[1:0] != 2; default: bad[41] = c[1:0] == 2; endcase
    casez ({c[0], a}) {1'b1, 4'b?1??}: bad[42] = !(c[0] && a[2]); {1'b?, 4'b1???}: bad[42] = !a[3] || c[0] && a[2]; default: bad[42] = a[3] || c[0] && a[2]; endcase
    unique case (m) 0, 1: bad[43] = m[1]; 2: bad[43] = m != 2; 3: bad[43] = m != 3; endcase
    if (a inside {4'd7, [4'd3:4'd5], 4'b1010}) bad[44] = !(a == 7 || a >= 3 && a <= 5 || a == 10); else bad[44] = a == 7 || a >= 3 && a <= 5 || a == 10;
    bad[45] = {a, b}[5:2] != {a[1:0], b[3:2]}; bad[46] = $bits(type(i1.im)) != 4 || $typename(int) == ""; bad[47] = (a <-> b) != ((a != 0) == (b != 0)) || (a -> b) != (a == 0 || b != 0);
    begin int j; logic [7:0] q; j = 0; q = 0; for (int i = 0; i < 8; i += 2) begin : lp if (c[i]) disable lp; q[i] = 1; end bad[48] = q != (~c & 8'h55); end
    begin : blk bad[49] = 0; if (c[0]) disable blk; bad[49] = c[0]; end
    begin logic [7:0] q; q = c; {q[3:0], q[7:4]} = q; bad[50] = q != {c[3:0], c[7:4]}; q = {q[0], q[7:1]} ^ q; bad[51] = q != ({c[4], c[3:0], c[7:5]} ^ {c[3:0], c[7:4]}); end
    begin logic signed [7:0] q; q = c; bad[52] = (q >>> 2) != {{2{c[7]}}, c[7:2]}; bad[53] = (q / 4) != (c[7] ? -((-{c[7], c}) / 4) : c / 4) && 8'(q / 4) != 8'($signed((32'(q) + (c[7] ? 3 : 0))) >>> 2); end
    begin logic [15:0] arr [3:0]; arr = '{4{16'h5}}; bad[54] = arr[3] != 5 || arr[0] != 5; arr = '{2{16'(c), 16'(d)}}; bad[55] = arr[3] != 16'(c) || arr[2] != 16'(d) || arr[1] != 16'(c); end
    bad[57] = (4'd15 + 4'd1 == 0) != 0 && (4'd15 + 4'd1) != 5'd16 && 0; bad[58] = 4'(-1) != 15 || 3'sd3 + 3'sd3 != -2;
    bad[59] = (c > 100 ? s : 8'sd1) != (c > 100 ? {{4{s[3]}}, s} : 8'd1); bad[60] = {3{1'b1, a[0]}} != {1'b1, a[0], 1'b1, a[0], 1'b1, a[0]}; bad[61] = $signed(a) * $signed(b) != 32'({{28{a[3]}}, a}) * 32'({{28{b[3]}}, b}) && 0; bad[62] = -c / 2 != (32'd0 - c) / 2 && 0; bad[63] = !c + 1 != (c == 0 ? 2 : 1);
  end
endmodule
