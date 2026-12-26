module t_ra1(input clk, input a, input [3:0] d, output logic [3:0] last, q);
  always_ff @(posedge clk) q <= d; assert property (@(posedge clk) a) else last <= q;
endmodule
module t_ra2(input clk, input a, input [3:0] d, output logic [3:0] last, q);
  always_ff @(posedge clk) q <= d; assert property (@(posedge clk) a) last = q; else last = ~q;
endmodule
module t_cv1(input clk, input a, b, input rst, output logic [3:0] n, m, k);
  cover property (@(posedge clk) a |-> b) n <= n + 1; assert property (@(posedge clk) disable iff (rst) a) m <= m + 1; else k <= k + 1;
endmodule
module t_cv2(input clk, input a, b, input rst, output logic [3:0] n, m, k);
  assert property (@(posedge clk) a |-> b) n <= n + 1; cover property (@(posedge clk) disable iff (rst) a) m <= m + 1; assert property (@(posedge clk) a |=> b) k <= k + 1;
endmodule
module t_df(input clk, input [3:0] a, output logic [3:0] y, output logic e);
  always_comb begin y = a; e = 0; assert #0 (y != 3) else e = 1; y = y + 1; end
endmodule
module t_df2(input clk, input [3:0] a, output logic [3:0] y, output logic e);
  always_ff @(posedge clk) begin y <= a; assert final (y != 3) else e <= ~e; end
endmodule
module t_smp(input clk, input [3:0] a, output logic [3:0] y, output logic e);
  wire [3:0] w = a + 1; always_ff @(posedge clk) y <= $sampled(w) ^ $past(w) ^ $past(a, 2);
endmodule
module t_smp2(input clk, input [3:0] a, output logic [3:0] y, output logic e);
  always_ff @(posedge clk) begin y <= a; if ($changed(y)) e <= ~e; end
endmodule
module t_lt1(input clk, input en, input [3:0] a, output logic [3:0] y);
  let mx(p, q) = p > q ? p : q; assign y = mx(a, 4'd5) + mx(a[1:0], 1);
endmodule
module t_un1(input clk, input [15:0] a, output [15:0] y, output [7:0] z);
  typedef union packed { logic [15:0] w; struct packed { logic [7:0] h; logic signed [7:0] l; } b; logic [3:0][3:0] n; } u; u x; assign x.w = a; assign y = x.b.l; assign z = {x.n[1], x.n[3]};
endmodule
module t_lhs(input clk, input [7:0] a, output logic [3:0] p, q, output logic c, output logic [7:0] m);
  always_ff @(posedge clk) begin {c, q, p} <= a + {q, p}; m[a[2:0]] <= ~m[a[2:0]]; m[7 -: 2] <= a[1:0]; end
endmodule
module t_asc(input clk, input [0:7] a, input [2:0] i, output [0:3] y, z, output w, output [0:7] v);
  assign y = a[2:5]; assign z = a[i[1:0] +: 4]; assign w = a[i]; assign v = {a[4 -: 3], a[1 +: 5]};
endmodule
module t_asc2(input clk, input [0:7] a, input [2:0] i, output logic [0:7] y, output logic [5:12] z);
  always_comb begin y = 0; y[i +: 2] = a[0:1]; z = 0; z[8 -: 3] = a[2:4]; z[4'd5 + i] = 1; end
endmodule
module t_vec(input clk, input [31:0] a, input [1:0] i, output logic [7:0] y, z, output logic [31:0] w);
  logic [0:3][7:0] m; logic [3:0][7:0] n; assign m = a; assign n = a; assign y = m[i]; assign z = n[i][6 -: 4] + m[1:2]; always_comb begin w = 0; w[i*8 +: 8] = m[3]; w[31 - i] ^= 1; end
endmodule
module t_wsig(input clk, input signed [99:0] a, b, input [6:0] n, output signed [99:0] x, y, z, w, output p, q, output [199:0] v);
  assign x = a / b; assign y = a % b; assign z = a >>> n; assign w = a * b; assign p = a < b; assign q = -a >= b; assign v = a * b;
endmodule
module t_op(input clk, input signed [7:0] a, input [7:0] b, output logic signed [15:0] x, y, z, output logic [7:0] w);
  always_comb begin x = a; x >>>= 2; y = a; y += b; y -= a; z = a; z /= 3; z *= a; w = b; w <<<= 1; w %= 7; w |= a; end
endmodule
module t_xz(input clk, input [3:0] a, output logic [3:0] y, z, output e, f, g);
  always_comb begin casez (a) 4'b1??0: y = 1; 4'b01x0: y = 2; 4'b0z11: y = 3; default: y = 0; endcase casex (a) 4'b1xx0: z = 1; 4'b0?x1: z = 2; default: z = 3; endcase end
  assign e = a ==? 4'b1x0?; assign f = a !=? 4'b1x0?; assign g = a === 4'b1x00;
endmodule
module t_xc(input clk, input [3:0] a, output logic [3:0] y);
  always_comb case (a) 4'b1x00: y = 1; 4'b1z00: y = 2; 4'b1000: y = 3; default: y = 4; endcase
endmodule
