typedef struct packed { logic signed [3:0] s; logic [3:0] u; logic signed [7:0] t; } st_t;
module subs(input signed [3:0] a, output signed [3:0] y, output signed [7:0] z); assign y = a; assign z = a; endmodule
module subw(input [7:0] a, output [7:0] y); assign y = a; endmodule
module subp #(parameter signed [7:0] P = 0, parameter Q = 4'd15 + 4'd1) (output [7:0] y, output [7:0] q); assign y = P >>> 1; assign q = Q; endmodule
module t_e1(input clk, input [3:0] a, b, input signed [3:0] s, r, input [7:0] c, d, input signed [7:0] t, input [2:0] n, output logic [63:0] bad, output logic [31:0] bad2);
  st_t st; assign st = {a, b, c};
  logic signed [3:0][7:0] pa; assign pa = {c, d, c ^ d, t};
  logic [31:0] vv; assign vv = {c, d, t, c};
  function automatic [7:0] f(input [7:0] x); return x; endfunction
  function automatic signed [7:0] fs(input signed [7:0] x); return x; endfunction
  function automatic logic signed [3:0] g4(input signed [3:0] x); return x; endfunction
  wire [7:0] py, pq, sw, sz2; wire [7:0] sy; wire signed [7:0] uy;
  subs u0(.a(s), .y(sy), .z()); subw u1(.a(s), .y(sw)); subw u2(.a(a + b), .y(sz2)); subp #(.P(-8'sd128)) u3(py, pq);
  wire [4:0] s5 = {1'b0, a} + {1'b0, b}; wire [3:0] s4 = s5[3:0];
  wire [7:0] sx = {{4{s[3]}}, s}, rx = {{4{r[3]}}, r}; wire [15:0] tx = {{8{t[7]}}, t};
  wire [7:0] stsx = {{4{a[3]}}, a};
  always_comb begin
    bad = 0; bad2 = 0;
    bad[0] = 8'(a + b) != {4'b0, s4};       // self-determined inside a cast
    begin logic [7:0] q; q = 8'(s); bad[1] = q != sx; end
    begin logic [15:0] q; q = 8'(s); bad[2] = q != {{8{s[3]}}, sx}; end
    begin logic [7:0] q; q = st.s; bad[3] = q != stsx; end
    begin logic [7:0] q; q = pa[1]; bad[4] = q != (c ^ d); end
    begin logic [15:0] q; q = pa[1]; bad[5] = q != {8'b0, c ^ d}; end
    begin logic [15:0] q; q = pa; bad[6] = q != {c ^ d, t}; end
    begin logic [39:0] q; q = pa; bad[7] = q != {{8{c[7]}}, c, d, c ^ d, t}; end
    begin logic [7:0] q; q = (a + b) >> 1; bad[8] = q != {4'b0, s5[4:1]}; end
    begin logic [7:0] q; q = {a + b} >> 1; bad[9] = q != {5'b0, s4[3:1]}; end
    begin logic [7:0] q; q = f(a + b); bad[10] = q != {3'b0, s5}; end
    begin logic [7:0] q; q = f(s); bad[11] = q != sx; end
    begin logic [15:0] q; q = fs(c); bad[12] = q != {{8{c[7]}}, c}; end
    begin logic [15:0] q; q = g4(s) + r; bad[13] = q != {{8{sx[7]}}, sx} + {{8{rx[7]}}, rx}; end
    begin logic [15:0] q; q = g4(s) + a; bad[14] = q != {12'b0, s} + {12'b0, a}; end
    if (a + b) bad[15] = s4 == 0; else bad[15] = s4 != 0;
    bad[16] = (!(a + b)) != (s4 == 0);
    bad[17] = ((a + b) && 1'b1) != (s4 != 0);
    bad[18] = ((a + b) ? 1'b1 : 1'b0) != (s4 != 0);
    bad[19] = vv[a + b] != vv[s4];
    bad[20] = vv[a + b +: 4] != vv[s4 +: 4];
    bad[21] = (|(a + b)) != (s4 != 0);
    begin logic [7:0] q; q = c >> (a + b); bad[22] = q != c >> s4; end
    begin logic [7:0] q; q = $signed(c) >>> 2; bad[23] = q != {{2{c[7]}}, c[7:2]}; end
    begin logic [7:0] q; q = ($signed(c) >>> 2) + d; bad[24] = q != {2'b0, c[7:2]} + d; end
    begin logic [15:0] q; q = ($signed(c) >>> 2); bad[25] = q != {{10{c[7]}}, c[7:2]}; end
    begin logic [7:0] q; q = a[0] ? s : a; bad[26] = q != (a[0] ? {4'b0, s} : {4'b0, a}); end
    begin logic [7:0] q; q = a[0] ? s : r; bad[27] = q != (a[0] ? sx : rx); end
    begin logic [7:0] q; q = -a; bad[28] = q != 8'd0 - {4'b0, a}; end
    begin logic [7:0] q; q = ~a; bad[29] = q != {4'hf, ~a}; end
    begin logic [7:0] q; q = {~a}; bad[30] = q != {4'h0, ~a}; end
    bad[31] = (s < a) != ({1'b0, s} < {1'b0, a});
    bad[32] = (s < r) != ({~s[3], s[2:0]} < {~r[3], r[2:0]});
    bad[33] = (s == c) != ({4'b0, s} == c);
    bad[34] = (s == t) != (sx == t);
    bad[35] = (a - b < 1) != (32'(a) - 32'(b) == 0);
    bad[36] = (a - b > c) != ((8'(a) - 8'(b)) > c);
    begin case (s) 4'shf: bad[37] = s != 4'hf; -2: bad[37] = s != 4'he; default: bad[37] = s >= 4'he; endcase end
    begin case (s) -1: bad[38] = 1; 8'd15: bad[38] = s != 4'hf; default: bad[38] = s == 4'hf; endcase end   // unsigned: s = 15, -1 = ffffffff
    bad[39] = sy != sx; bad[40] = sw != sx; bad[41] = sz2 != {3'b0, s5}; bad[42] = py != 8'hc0; bad[43] = pq != 0;
    begin logic [7:0] q; q = st.s + st.t; bad[44] = q != stsx + c; end
    begin logic [15:0] q; q = st.s + st.t; bad[45] = q != {{8{stsx[7]}}, stsx} + {{8{c[7]}}, c}; end
    begin logic [15:0] q; q = st.s * st.u; bad[46] = q != 16'(a) * 16'(b); end
    begin logic [15:0] q; q = s * r; bad[47] = q != 16'(sx * rx) && q[7:0] != 8'(sx*rx); end
    begin logic [7:0] q; q = c << n << 1; bad[48] = q != 8'(16'(c) << (4'(n) + 1)); end
    begin logic [15:0] q; q = {2{a + b}}; bad[49] = q != {8'b0, s4, s4}; end
    begin logic [7:0] q; q = signed'(a); bad[50] = q != {{4{a[3]}}, a}; end
    begin logic [7:0] q; q = unsigned'(s); bad[51] = q != {4'b0, s}; end
    begin logic [31:0] q; q = int'(s) + int'(a); bad[52] = q != {{24{sx[7]}}, sx} + {28'b0, a}; end
    begin logic [15:0] q; q = byte'(c); bad[53] = q != {{8{c[7]}}, c}; end
    begin logic [15:0] q; q = shortint'(c) + s; bad[54] = q != 16'(c) + {{8{sx[7]}}, sx}; end
    begin logic [7:0] q; q = $unsigned(s) + r; bad[55] = q != {4'b0, s} + {4'b0, r}; end
    begin logic [8:0] q; q = '1; bad[56] = q != 9'h1ff; end
    bad[57] = (c == '1) != (c == 8'hff);
    begin logic [8:0] q; q = {1'b0, c} + '1; bad[58] = q != {1'b0, c} + 9'h1ff; end
    begin logic [15:0] q; q = t / s; bad[59] = s != 0 && !(t == 8'h80 && s == 4'hf) && q != 16'($signed(32'($signed(t)) / 32'($signed(s)))); end
    begin logic [15:0] q; q = t % 4'd3; bad[60] = q != 16'(c * 0 + 8'(t)) % 16'd3; end
    bad[61] = $signed(s5) != $signed({s5});
    bad[62] = (t >>> a) != 8'($signed({{32{t[7]}}, t}) >>> a);
    bad[63] = $countones(a + b) != 32'(s4[0]) + 32'(s4[1]) + 32'(s4[2]) + 32'(s4[3]);
    bad2[0] = (c > t) != (c > {t});
    bad2[1] = (t > -1) != !t[7];
    bad2[2] = (t > -8'd1);
    begin logic [15:0] q; q = t * 3; bad2[3] = q != tx * 16'd3; end
    begin logic [15:0] q; q = t * 8'd3; bad2[4] = q != {8'b0, t} * 16'd3; end
    begin logic [15:0] q; q = t; q += s; bad2[5] = q != tx + {{8{sx[7]}}, sx}; end
    begin logic [15:0] q; q = c; q >>= a[1:0] + b[1:0]; bad2[6] = q != 16'(c) >> 2'(a[1:0] + b[1:0]); end
    begin logic signed [15:0] q; q = t; q >>>= 3; bad2[7] = q != {{3{tx[15]}}, tx[15:3]}; end
    begin logic signed [15:0] q; q = t; q /= 2; bad2[8] = q != (tx[15] ? -((-tx) >> 1) : tx >> 1); end
    begin logic [15:0] q; q = $signed({c, d}) >>> 4 | 16'h0; bad2[9] = q != {4'b0, c, d[7:4]}; end
    begin logic [7:0] q; q = (c + d) / 2; bad2[10] = q != 8'((9'(c) + 9'(d)) >> 1); end
    begin logic [7:0] q; q = (c + d) / 8'd2; bad2[11] = q != {1'b0, 7'((c + d) >> 1)} && q != 8'(8'(c + d) >> 1); end
    begin logic [7:0] q; q = (c + d + 8'd1) >> 1; bad2[12] = q != {1'b0, 7'(8'(c + d + 8'd1) >> 1)}; end
    begin logic [7:0] q; q = (c + d + 1) >> 1; bad2[13] = q != 8'((10'(c) + 10'(d) + 10'd1) >> 1); end
    begin int i; i = c - d; bad2[14] = i != $signed({24'b0, c}) - $signed({24'b0, d}); end
    begin int i; i = t - d; bad2[15] = i != $signed({24'b0, t}) - $signed({24'b0, d}); end
    bad2[16] = (c - d < 0);
    bad2[17] = (c - d >= 0) != 1;
    bad2[18] = ($signed(c - d) < 0) != (8'(c - d) >> 7 != 0);
    begin logic [3:0] q; q = c / 16; bad2[19] = q != c[7:4]; end
    bad2[20] = {a + b, 1'b0} != {s4, 1'b0};
    bad2[21] = (a ** 2) != 32'(a) * 32'(a) && 4'(a ** 2) != 4'(a * a);
    begin logic [9:0] q; q = 2 ** n; bad2[22] = q != 10'd1 << n; end
    begin logic [9:0] q; q = 1 << n; bad2[23] = q != 10'd1 << n; end
    begin logic [9:0] q; q = 1'b1 << n; bad2[24] = q != 10'd1 << n; end
    bad2[25] = ((1'b1 << n) == 0) != (n != 0);
    bad2[26] = (~a == 4'(~a)) != 1;
    bad2[27] = (~a == 8'(4'(~a)) ) != 0 && (~a != {4'hf, ~a});
    bad2[28] = (a ~^ b) != ~(a ^ b);
    bad2[29] = (c inside {[8'h10 : 8'h20], 8'hff}) != (c >= 8'h10 && c <= 8'h20 || c == 8'hff);
    bad2[30] = c[a] != (8'(c >> a) & 8'd1) && a < 8;
  end
endmodule
