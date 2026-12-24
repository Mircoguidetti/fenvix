//@ to_table_comb - clk=2
module to_table_comb(input clk, input [2:0] a, b, output logic [3:0] y, output logic [6:0] z);
  always_comb begin y = 0; z = 7'h11; if (a == b) y = 4'd7; else if (a > b) begin y = a - b; if (b[0]) z = {a, b, 1'b1}; else z[3:0] = a ^ b; end else y = {1'b1, b - a}; if (a[2] & b[1]) z[6] = ~z[6]; y = y + (a[1] ? 4'd3 : 4'd1); end
endmodule
//@ to_table_reg - clk=2
module to_table_reg(input clk, input [2:0] a, b, output logic [3:0] y, output logic [6:0] z);
  always_ff @(posedge clk) begin if (a == b) y <= 4'd7; else if (a > b) begin y <= a - b; if (b[0]) z <= {a, b, 1'b1}; else z[3:0] <= a ^ b; end if (a[2] & b[1]) z[6] <= a[0]; if (a == 3 && b != 2) y <= {a[0], b}; end
endmodule
//@ to_table_state - clk=2
module to_table_state(input clk, input go, stop, output logic [2:0] s, output logic busy, done);
  always_ff @(posedge clk) begin done <= 0; case (s) 0: if (go) begin s <= 1; busy <= 1; end 1: s <= stop ? 3'd4 : 3'd2; 2: s <= 3; 3: if (stop) s <= 4; 4: begin s <= 0; busy <= 0; done <= 1; end default: s <= 0; endcase end
endmodule
//@ to_table_self - clk=2
module to_table_self(input clk, input [1:0] a, output logic [3:0] n, m);
  always_ff @(posedge clk) begin if (n > 9) n <= 0; else if (a == 1) n <= n + 1; else if (a == 2) n <= n + 3; else if (a == 3 && n != 0) n <= n - 1; if (n[0] ^ m[1]) m <= {m[2:0], a[0]}; else if (n == 4) m <= 9; end
endmodule
//@ to_table_signed - clk=2
module to_table_signed(input clk, input signed [2:0] a, b, output logic signed [5:0] y); always_comb begin y = 0; if (a < b) y = a * b; else if (a == b) y = a >>> 1; else begin y = a - b; if (y > 3) y = -y; if (y < -2) y = y / 2; end y = y ^ {5'b0, a[0]}; end endmodule
//@ to_case_const - clk=2
module to_case_const(input clk, input [3:0] a, output logic [6:0] y); always_comb case (a) 0: y = 7'h3f; 1: y = 7'h06; 2: y = 7'h5b; 3: y = 7'h4f; 4: y = 7'h66; 5: y = 7'h6d; 6: y = 7'h7d; 7: y = 7'h07; 8: y = 7'h7f; 9: y = 7'h6f; 12: y = 7'h39; default: y = 7'h40; endcase endmodule
//@ to_case_hold - clk=2
module to_case_hold(input clk, input [3:0] a, output logic [6:0] y, output logic [79:0] w); always_ff @(posedge clk) case (a) 0: begin y <= 7'h3f; w <= 5; end 1: y <= 7'h06; 2: begin y <= 7'h5b; w <= '1; end 3: y <= 7'h4f; 4: w <= 80'h1234_5678_9abc_def0_1111; 5: y <= 7'h6d; 6: begin w <= 0; y <= 1; end 9: y <= 7'h6f; endcase endmodule
//@ to_case_partial - clk=2
module to_case_partial(input clk, input [3:0] a, output logic [11:0] y); always_comb begin y = 12'habc; case (a) 0: y[3:0] = 1; 1: y[7:4] = 2; 2: y[11:8] = 3; 3: y[0] = 1; 4: y = 0; 5: y[9:2] = 8'h5a; 6: y[3:0] = 9; 7: y[5:1] = 0; 11: y[11:4] = 7; default: ; endcase end endmodule
//@ to_case_overlap - clk=2
module to_case_overlap(input clk, input [5:0] a, output logic [3:0] y); always_comb casez (a) 6'b1?????: y = 1; 6'b?1???0: y = 2; 6'b01????: y = 3; 6'b???11?: y = 4; 6'b00???1: y = 5; 6'b0001??: y = 6; 6'b0: y = 7; default: y = 8; endcase endmodule
//@ to_case_vars - clk=2
module to_case_vars(input clk, input [3:0] a, b, c, output logic [3:0] y); always_comb case (a) b: y = 1; c: y = 2; b + c: y = 3; 4'd5: y = 4; b, 4'd7: y = 5; default: y = 6; endcase endmodule
//@ to_case_wide - clk=2
module to_case_wide(input clk, input [2:0] s, input [9:0] n, output logic [3:0] y); wire [99:0] a = {87'b0, n, s} << (s * 11); always_comb case (a) 100'd1 << 11: y = 1; 100'h9: y = 2; {87'b0, 10'd0, 3'd0}: y = 3; {n, 90'd2}: y = 4; default: y = a[50] ? 5 : 6; endcase endmodule
//@ to_case_true - clk=2
module to_case_true(input clk, input [7:0] r, output logic [3:0] g); always_comb case (1'b1) r[0] & r[1]: g = 0; r[1]: g = 1; r[2], r[3]: g = 2; !r[4]: g = 3; r[5] ^ r[6]: g = 4; default: g = 5; endcase endmodule
//@ to_case_false - clk=2
module to_case_false(input clk, input [3:0] r, output logic [2:0] g); always_comb unique0 case (1'b0) r[0]: g = 1; r[1]: g = 2; r[2]: g = 3; default: g = 4; endcase endmodule
//@ to_case_signed - clk=2
module to_case_signed(input clk, input signed [3:0] a, input [5:0] b, output logic [2:0] y, z); always_comb begin case (a) -4'sd1: y = 1; -4'sd8: y = 2; 4'sd3: y = 3; 5'sd15: y = 4; default: y = 0; endcase case (a) 6'd63: z = 1; 6'd15: z = 2; b: z = 3; default: z = 4; endcase end endmodule
//@ to_case_nested - clk=2
module to_case_nested(input clk, input [2:0] a, b, output logic [3:0] y); function automatic [3:0] f(input [2:0] p, q); case (p) 0, 1: case (q) 1: return 9; 2, 5: f = 3; default: f = 4; endcase 2: return p + q; 3: f = q; default: case (q) 7: f = 1; default: return 14; endcase endcase f = f + 1; endfunction assign y = f(a, b) ^ f(b, a); endmodule
//@ to_case_mem - clk=2
module to_case_mem(input clk, input [2:0] a, input [7:0] d, output logic [7:0] y); logic [7:0] m [0:3]; always_ff @(posedge clk) case (a) 0: m[0] <= d; 1: m[1] <= d; 2: m[2] <= m[0]; 3: m[3] <= 8'h33; 4: begin m[0] <= m[1]; m[1] <= m[0]; end 5: m[d[1:0]] <= 1; 6: y <= m[d[1:0]]; default: y <= m[3]; endcase endmodule
//@ to_case_side - clk=2
module to_case_side(input clk, input [2:0] a, output logic [7:0] y); always_ff @(posedge clk) begin automatic logic [2:0] t = a; case (t) 0: t = 1; 1: begin t = 2; y <= 8'h10; end 2: t = 7; default: t = t - 1; endcase if (t == 1) y <= y + t; else y[2:0] <= t; end endmodule
//@ to_split_temp - clk=2
module to_split_temp(input clk, input c, input [7:0] a, b, output logic [7:0] q, r, s); logic [7:0] t; always_ff @(posedge clk) begin t = a; q <= t + 1; if (c) t = b; r <= t ^ q; if (!c) begin t = t + r; s <= t; end else s <= s + t; end endmodule
//@ to_split_chain - clk=2
module to_split_chain(input clk, input c, input [7:0] a, output logic [7:0] q, r, s); logic [7:0] t, u; always_ff @(posedge clk) begin if (c) u = a; t = u; q <= t; u = q + 1; r <= u; if (t[0]) u = r; s <= u ^ t; end endmodule
//@ to_split_order - clk=2
module to_split_order(input clk, input [1:0] c, input [7:0] a, output logic [7:0] q, r); always_ff @(posedge clk) begin q <= a; r <= q; if (c[0]) q <= r; if (c[1]) begin r <= a; q <= q + 1; end if (&c) {q, r} <= {r, q}; end endmodule
//@ to_split_task - clk=2
module to_split_task(input clk, input [1:0] c, input [7:0] a, output logic [7:0] q, r); logic [7:0] t; task p(input [7:0] x); t = t + x; q <= t; endtask always_ff @(posedge clk) begin t = a; if (c[0]) p(3); r <= t; if (c[1]) p(r); t = 0; end endmodule
//@ to_reorder - clk=2
module to_reorder(input clk, input [1:0] c, input [7:0] a, b, output logic [7:0] q, r, s); logic [7:0] x, y; always_comb begin x = a; if (c[0]) x = b; y = x + 1; x = y ^ a; if (c[1]) y = x; q = x; r = y; x = r - q; s = x; end endmodule
//@ to_mem_wide - clk=2
module to_mem_wide(input clk, input [2:0] i, j, input [69:0] d, input [1:0] e, output logic [69:0] q); logic [69:0] m [0:7]; always_ff @(posedge clk) begin if (e[0]) m[i][40:20] <= d[40:20]; if (e[1]) m[j][69:35] <= d[34:0]; m[i ^ j][0] <= d[0]; q <= m[i]; end endmodule
//@ to_mem_same - clk=2
module to_mem_same(input clk, input [1:0] i, j, input [7:0] a, b, input [1:0] e, output logic [7:0] q, r); logic [7:0] m [0:3]; always_ff @(posedge clk) begin m[i] <= a; if (e[0]) m[j] <= b; if (e[1]) m[0] <= m[i] + m[j]; q <= m[j]; end assign r = m[i]; endmodule
//@ to_mem_2d - clk=2
module to_mem_2d(input clk, input [1:0] i, j, input [7:0] a, input e, output logic [7:0] q); logic [7:0] m [0:3][0:3]; always_ff @(posedge clk) begin m[i][j] <= a; if (e) m[j][i][3:0] <= m[i][j][7:4]; q <= m[j][j] ^ m[~i][i]; end endmodule
//@ to_mem_blocking - clk=2
module to_mem_blocking(input clk, input [1:0] i, j, input [7:0] a, output logic [7:0] q, r); logic [7:0] m [0:3]; always_ff @(posedge clk) begin m[i] = a; m[j] = m[i] + 1; q <= m[i]; m[i][1:0] = m[j][7:6]; r <= m[0] + m[j]; end endmodule
//@ to_loop_queue - clk=2
module to_loop_queue(input clk, input [99:0] x, input [6:0] a, input [69:0] d, output logic [69:0] q); logic [69:0] m [0:99]; always_ff @(posedge clk) begin for (int i = 0; i < 100; i++) begin if (x[i]) m[i][50:10] <= d[40:0] + i; if (x[99 - i]) m[(i + 1) % 100][33:30] <= i; end if (a < 100) m[a] <= d; q <= a < 100 ? m[a] : 0; end endmodule
//@ to_loop_queue_same - clk=2
module to_loop_queue_same(input clk, input [99:0] x, input [2:0] a, input [7:0] d, output logic [7:0] q); logic [7:0] m [0:7]; always_ff @(posedge clk) begin for (int i = 0; i < 100; i++) if (x[i]) m[i[2:0]] <= m[i[2:0]] + i; q <= m[a]; end endmodule
//@ to_loop_queue_2d - clk=2
module to_loop_queue_2d(input clk, input [99:0] x, input [3:0] a, input [7:0] d, output logic [7:0] q); logic [7:0] m [0:3][0:3]; always_ff @(posedge clk) begin for (int i = 0; i < 100; i++) if (x[i]) m[i[1:0]][i[3:2]][i[6:4]] <= d[i[2:0]] ^ m[i[3:2]][i[1:0]][0]; q <= m[a[3:2]][a[1:0]]; end endmodule
//@ to_loop_bits - clk=2
module to_loop_bits(input clk, input [99:0] x, input [7:0] d, output logic [99:0] q, output logic [7:0] r); always_ff @(posedge clk) begin for (int i = 0; i < 100; i++) begin if (x[i]) q[i] <= ^d; else if (i > 3) q[i - 3] <= q[i]; if (q[i]) r <= r ^ i; end end endmodule
//@ to_loop_life - clk=2
module to_loop_life(input clk, input [99:0] x, output logic [7:0] n, z, w); always_comb begin n = 0; z = 8'hff; w = 0; for (int i = 0; i < 100; i++) begin if (x[i]) n = n + 1; if (n == 3 && z == 8'hff) z = i; w = n ^ w; if (w == 77) break; end end endmodule
//@ to_loop_return - clk=2
module to_loop_return(input clk, input [99:0] x, input [6:0] k, output logic [7:0] y); function automatic [7:0] f(input [99:0] v, input [6:0] k); logic [6:0] c; c = 0; for (int i = 0; i < 100; i++) begin if (v[i]) c = c + 1; if (c == k) return i; end return 8'hee; endfunction assign y = f(x, k) + f(~x, 3); endmodule
//@ to_loop_mem_blocking - clk=2
module to_loop_mem_blocking(input clk, input [7:0] d, input [6:0] a, output logic [7:0] q); logic [7:0] m [0:99]; always_ff @(posedge clk) begin automatic logic [7:0] c = d; for (int i = 0; i < 100; i++) begin automatic logic [7:0] t = m[i]; m[i] = c; c = t + 1; end q <= c ^ (a < 100 ? m[a] : 8'h0); end endmodule
