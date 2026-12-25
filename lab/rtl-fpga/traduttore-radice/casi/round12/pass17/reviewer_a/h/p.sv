module t_1(input clk, input [7:0] a, output [7:0] o); function automatic [7:0] f(input [7:0] x); f = 0; for (int i = 0; i < 8; i++) f[i+1] = x[i]; endfunction assign o = f(a); endmodule
module t_2(input clk, input [7:0] a, output logic [7:0] o); always_comb begin o = 0; for (int i = 0; i < 8; i++) o[i+1] = a[i]; end endmodule
module t_3(input clk, input [7:0] a, output logic [7:0] o); always_comb begin o = 0; for (int i = 7; i >= 0; i--) o[i-1] = a[i]; end endmodule
module t_4(input clk, input [7:0] a, output logic [7:0] o); always_comb begin o = 0; for (int i = 0; i < 8; i = i + 2) o[i+2 -: 2] = a[i +: 2]; end endmodule
module t_5(input clk, input [7:0] a, output logic [7:0] o); initial for (int i = 0; i <= 8; i++) o[i] = i[0]; always_ff @(posedge clk) o <= o ^ a; endmodule
module t_6(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] t [8]; initial for (int i = 0; i <= 8; i++) t[i] = i + 1; assign o = t[a[2:0]]; endmodule
module t_7(input clk, input [7:0] a, output logic [7:0] o); typedef struct packed {logic [3:0] h; logic [3:0] l;} s; s x; always_comb begin x = 0; for (int i = 0; i < 4; i++) x.l[i+1] = a[i]; o = x; end endmodule
module t_8(input clk, input [7:0] a, output logic [7:0] o); always_comb begin o = 0; for (int i = 0; i < 8; i++) if (i < 7) o[i+1] = a[i]; end endmodule
module t_9(input clk, input [7:0] a, output logic [7:0] o); logic [2:0] i; always_comb begin o = 0; i = 0; repeat (8) begin o[i + 1] = a[i]; i = i + 1; end end endmodule
module t_a(input clk, input [7:0] a, output logic [7:0] o); logic [3:0] n; always_ff @(posedge clk) begin n <= n + 1; o[n] <= a[0]; end endmodule
module t_b(input clk, input [7:0] a, output logic [7:0] o); logic [3:0] n; always_ff @(posedge clk) begin if (n == 7) n <= 0; else n <= n + 1; o[n] <= a[0]; end endmodule
module t_c(input clk, input [7:0] a, output logic [7:0] o); always_latch if (!clk) for (int i = 0; i < 8; i++) o[i ^ 8] = a[i]; endmodule
module t_d(input clk, input [7:0] a, output logic [7:0] o); task tk(input int k); o[k] <= a[k[2:0]]; endtask always_ff @(posedge clk) for (int i = 0; i < 9; i++) tk(i); endmodule
module t_e(input clk, input [7:0] a, output logic [7:0] o); genvar i; for (i = 0; i < 8; i++) always_ff @(posedge clk) o[i+1] <= a[i]; endmodule
module t_f(input clk, input [7:0] a, output logic [7:0] o); logic [1:0][3:0] v; always_ff @(posedge clk) begin v[a[2:1]][a[5:3]] <= a[0]; end assign o = v; endmodule
module t_g(input clk, input [7:0] a, input [2:0] w, output logic [7:0] o); logic [5:0] m [6]; always_ff @(posedge clk) m[w] <= a[5:0]; assign o = m[w]; endmodule
module t_h(input clk, input [7:0] a, output logic [1:8] o); always_ff @(posedge clk) for (int i = 0; i < 8; i++) o[i] <= a[i]; endmodule
module t_i(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] m [1:4]; always_ff @(posedge clk) for (int i = 0; i < 4; i++) m[i] <= a + i; assign o = m[1] ^ m[2] ^ m[3] ^ m[4]; endmodule
