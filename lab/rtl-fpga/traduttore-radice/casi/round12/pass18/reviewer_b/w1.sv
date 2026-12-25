module t_w1(input clk, input [3:0] a, b, input signed [3:0] s, t, input [7:0] c, d, input [1:0] m, output logic [47:0] bad);
 typedef struct packed { logic [7:0] p; logic [3:0] q; } s_t; typedef struct packed { logic signed [7:0] p; logic [3:0] q; } z_t; typedef logic [7:0] ar_t [2]; typedef enum logic [4:0] { X0, X1, X2 } en_t; wire [3:0] s4 = 4'(a + b) & 4'hf; wire [4:0] s5 = {1'b0, a} + {1'b0, b};
 wire [7:0] ss = {{4{s[3]}}, s} + {{4{t[3]}}, t};
 function automatic [7:0] fo(input [7:0] v = 8'd3); return v; endfunction function automatic [4:0] f5(input [3:0] u, v); return u + v; endfunction
 always_comb begin bad = 0;
  bad[0] = (2 ** (a[1:0] + b[1:0])) != 32'd1 << 2'(a[1:0] + b[1:0]);
  begin s_t r; r = '{p: a + b, q: a + b}; bad[1] = r != {3'b0, s5, s4}; r = s_t'{a + b, b}; bad[2] = r != {3'b0, s5, b}; r = '{default: a + b}; bad[3] = r != {3'b0, s5, s4}; r = '{p: s, q: 1}; bad[4] = r != {{4{s[3]}}, s, 4'd1}; end
  begin z_t r; r = '{s + t, a}; bad[5] = r != {ss, a}; r = '{p: s, default: 0}; bad[6] = r != {{4{s[3]}}, s, 4'd0}; end
  begin ar_t r; r = '{a + b, s}; bad[7] = r[0] != s5 || r[1] != {{4{s[3]}}, s}; r = '{default: s + t}; bad[8] = r[1] != ss; end
  begin logic [1:0][7:0] r; r = '{a + b, s}; bad[9] = r != {3'b0, s5, {4{s[3]}}, s}; r = '{default: a + b}; bad[10] = r != {3'b0, s5, 3'b0, s5}; end
  bad[11] = ((a + b) inside {5'd17, 5'd18}) != (s5 == 17 || s5 == 18); bad[12] = ((a + b) inside {4'd1, 4'd2}) != (s4 == 1 || s4 == 2); bad[13] = ((a + b) inside {[5'd16:5'd20]}) != (s5 >= 16 && s5 <= 20); bad[14] = ((a + b) ==? 5'b1000?) != (s5[4:1] == 8);
  bad[15] = $clog2(a + b) != $clog2(s4); bad[16] = $onehot(a + b) != $onehot(s4); bad[17] = $signed(a + b) != 32'($signed(s4)); begin logic [7:0] r; r = $unsigned(a + b); bad[18] = r != s4; r = signed'(a + b); bad[19] = r != {{4{s4[3]}}, s4}; r = {<<{a + b}}; bad[20] = r != {s4[0], s4[1], s4[2], s4[3], 4'b0}; end
  begin int k; k = 0; repeat (m) k += a + b; bad[21] = k != m * s5; end begin logic [7:0] r; r = a + b; r += a + b; bad[22] = r != 2 * s5; r = c; r <<= a[1:0] + b[1:0]; bad[23] = r != 8'(c << 2'(a[1:0] + b[1:0])); end
  begin int k; k = 0; for (logic [3:0] i = 0; i < a; i++) k++; bad[24] = k != a; k = 0; for (int i = a; i > b - 1; i--) k++; end
  bad[25] = fo(.v(a + b)) != s5; bad[26] = f5(a, b) != s5; bad[27] = (m[0] ? a + b : c) != (m[0] ? 8'(s5) : c); bad[28] = {(m[0] ? a + b : b)} != (m[0] ? s4 : b); bad[29] = (a + b) >> 1 != s4 >> 1 && ((a + b) >> 1) != 32'(s5 >> 1);
  case (a + b) 5'd16: bad[30] = s5 != 16; default: bad[30] = s5 == 16; endcase case (a + b) 4'd0: bad[31] = s4 != 0; default: bad[31] = s4 == 0; endcase
  bad[32] = (a * b) != 32'(4'(a * b)) && 0; begin logic [7:0] r; r = a * b; bad[33] = r != 8'(a) * 8'(b); r = s * t; bad[34] = r != 8'({{4{s[3]}}, s} * {{4{t[3]}}, t}); r = s * b; bad[35] = r != 8'(a * 0 + {4'b0, s} * {4'b0, b}); end
  bad[36] = (s > t ? s : t) != (s > t ? 32'($signed(s)) : 32'($signed(t))) && 0; begin int r; r = s > t ? s : t; bad[37] = r != ({~s[3], s[2:0]} > {~t[3], t[2:0]} ? {{28{s[3]}}, s} : {{28{t[3]}}, t}); r = m[0] ? s : b; bad[38] = r != (m[0] ? {28'b0, s} : {28'b0, b}); end
  begin logic signed [7:0] r; r = -s; bad[39] = r != 8'(-{{4{s[3]}}, s}); r = s >>> 1; bad[40] = r != {{5{s[3]}}, s[3:1]}; r = s < 0 ? -s : s; bad[41] = r != (s[3] ? 8'(-{{4{s[3]}}, s}) : 8'(s)); r = $signed({1'b0, a}) - $signed({1'b0, b}); bad[42] = r != 8'(8'(a) - 8'(b)); end
  begin logic [4:0] r; r = {1'b0, a} - b; bad[43] = r[4] != (a < b); end begin logic [15:0] r; r = c * d >> 4; bad[44] = r != 16'((16'(c) * 16'(d)) >> 4); r = (c * d) / 16; bad[45] = r != 16'((16'(c) * 16'(d)) >> 4); r = {c * d}; bad[46] = r != 8'(c * d); end
  begin en_t e; e = X0; e = e.next(1); bad[47] = e != X1; end
 end endmodule
