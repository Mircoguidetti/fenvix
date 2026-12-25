module t_o1(input [7:0] a, b, c, d, input [1:0] i, j, input [7:0] x, output logic [15:0] bad);
 typedef struct packed { logic [7:0] p, q; } s_t; 
 always_comb begin bad = 0;
  begin s_t s; s = {a, b}; s = '{p: s.q, q: s.p}; bad[0] = s != {b, a}; end
  begin logic [7:0] m [4]; m = '{a, b, c, d}; {m[i], m[j]} = {m[j], m[i]}; begin logic [31:0] w; logic [7:0] ei, ej; w = {d, c, b, a}; ei = 8'(w >> (8 * i)); ej = 8'(w >> (8 * j)); bad[1] = m[i] != ej || (i != j && m[j] != ei); end end
  begin logic [7:0] m [4]; logic [1:0] k; m = '{a, b, c, d}; k = i; {k, m[k]} = {j, x}; bad[2] = m[i] != x || (i != j && m[j] == x && 8'({d, c, b, a} >> (8 * j)) != x); end
  begin logic [7:0] m [4]; logic [1:0] k; m = '{a, b, c, d}; k = i; {m[k], k} = {x, j}; bad[3] = m[i] != x; end
  begin logic [31:0] m; logic [1:0] k; m = {d, c, b, a}; k = i; {k, m[8 * k +: 8]} = {j, x}; bad[4] = 8'(m >> (8 * i)) != x; end
  begin logic [7:0] u, v; u = a; v = b; {u, v} = {v, u}; bad[5] = u != b || v != a; {u, v} = {v, u} + 16'd1; bad[6] = {u, v} != 16'({a, b} + 16'd1); end
  begin logic [3:0][7:0] m; m = {d, c, b, a}; {m[0], m[1]} = {m[1], m[0]}; bad[7] = m != {d, c, a, b}; m[3:2] = {m[2], m[3]}; bad[8] = m != {c, d, a, b}; {m[i], m[j]} = {m[j], m[i]}; end
  begin s_t s [2]; s[0] = {a, b}; s[1] = {c, d}; {s[0].p, s[1].q} = {s[1].q, s[0].p}; bad[9] = s[0] != {d, b} || s[1] != {c, a}; s[0] = '{p: s[0].q, q: s[0].p}; bad[10] = s[0] != {b, d}; end
  begin logic [1:0] k; logic [7:0] m [4]; m = '{a, b, c, d}; k = i; m[k] = m[k] + {6'b0, k}; k = k + 1; m[k] += k; end
  begin logic [7:0] q; logic co; {co, q} = {1'b0, a} + b; {co, q} = {co, q} + q; bad[11] = {co, q} != 9'(9'(a + b) + 9'(8'(a + b))); end
  begin logic [7:0] u, v; {u[3:0], v} = {v[7:4] & 4'b0, a, 4'h5} >> 4; bad[12] = v != a; end
  begin logic [2:0] h; h = 3'b110; {h[0], h[1], h[2]} = h; bad[13] = h != 3'b011; end
 end endmodule
module t_o2(input clk, input rst, input [1:0] i, j, input [7:0] x, output [31:0] y, output bad); logic [7:0] m [4], g [4]; logic [1:0] k, l; 
 always_ff @(posedge clk) if (rst) begin m <= '{0, 1, 2, 3}; k <= 0; end else begin {k, m[k]} <= {i, x}; {m[i], m[j]} <= {m[j], m[i]}; end
 always_ff @(posedge clk) if (rst) begin for (int q = 0; q < 4; q++) g[q] <= q; l <= 0; end else begin l <= i; g[l] <= x; g[i] <= g[j]; g[j] <= g[i]; end assign y = {m[0], m[1], m[2], m[3]}; assign bad = y != {g[0], g[1], g[2], g[3]}; endmodule
module t_o3(input clk, input [7:0] a, output logic [31:0] y, output bad); // blocking pipeline with packed struct and concat
 typedef struct packed { logic [7:0] s0, s1, s2, s3; } p_t; p_t p; logic [31:0] g; always_ff @(posedge clk) begin p = '{s0: a, s1: p.s0, s2: p.s1, s3: p.s2}; y <= p; end logic [31:0] h; always_ff @(posedge clk) begin g <= {a, g[31:8]}; h <= g; end assign bad = 0; endmodule
module t_o4(input clk, input [3:0] a, output logic [3:0] y, output bad); logic [3:0] g; logic x0, x1, x2, x3; always_ff @(posedge clk) begin {x3, x2, x1, x0} = {x2, x1, x0, a[0]}; y <= {x3, x2, x1, x0}; end always_ff @(posedge clk) g <= {g[2:0], a[0]}; assign bad = y != g; endmodule
