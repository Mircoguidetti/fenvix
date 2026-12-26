module sub(input [7:0] d, output [7:0] q); assign q = d + 1; endmodule
module t_p1(input clk, input [7:0] a, output [7:0] o); wire [15:0] k = 16'hf731; sub s(k[12 +: 8], o); endmodule
module t_p2(input clk, input [7:0] a, output logic [7:0] o); wire [15:0] k = 16'hf731; always_comb if (k[12 +: 8] == 8'h0f) o = a; else o = ~a; endmodule
module t_p3(input clk, input [7:0] a, output logic [7:0] o); wire [15:0] k = 16'hf731; always_comb case (k[12 +: 8]) 8'h0f: o = a; 0: o = 5; default: o = ~a; endcase endmodule
module t_p4(input clk, input [7:0] a, output logic [7:0] o); wire [15:0] k = 16'hf731; function [7:0] f(input [7:0] x); f = x ^ 1; endfunction assign o = f(k[12 +: 8]); endmodule
module t_p5(input clk, input [7:0] a, output logic [7:0] o); wire [15:0] k = 16'hf731; logic [7:0] m [16]; always_ff @(posedge clk) m[a[3:0]] <= a; assign o = m[k[14 +: 4]]; endmodule
module t_p6(input clk, input [7:0] a, output logic [7:0] o); wire [15:0] k = 16'hf731; always_ff @(posedge clk) o[k[14 +: 3]] <= a[0]; endmodule
module t_p7(input clk, input [7:0] a, output logic [7:0] o); wire [15:0] n = 0; always_comb if (n / n == 1) o = a; else o = ~a; endmodule
module t_p8(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] n = 0; sub s(n / n, o); endmodule
module t_p9(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] n = 0; assign o = n % n + (n + a[0]) / (n + a[0]); endmodule
module t_pa(input clk, input [7:0] a, output logic [7:0] o); wire [15:0] k = 16'hf731; wire [4:0] n = 17; assign o = {8{k[n]}} ^ a; endmodule
module t_pb(input clk, input [7:0] a, output logic [7:0] o); wire [15:0] k = 16'hf731; assign o = {a[3:0], k[17:14]}; endmodule
module t_pc(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] k [3]; initial begin k[0] = 1; k[1] = 2; k[2] = 7; end wire [1:0] n = 3; assign o = k[n] ^ a; endmodule
module t_pd(input clk, input [7:0] a, output logic [7:0] o); wire [15:0] k = 16'hf731; always_ff @(posedge clk) repeat (k[14 +: 4]) o = o + 1; endmodule
module t_pe(input clk, input [7:0] a, output logic [7:0] o); wire [15:0] k = 16'hf731; always_ff @(posedge clk) for (int i = 0; i < k[14 +: 4]; i++) o[i[2:0]] <= a[i[2:0]]; endmodule
module t_pf(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] n = 0; wire [7:0] m = 3; assign o = m / n + a; endmodule
module t_pg(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] n = 0; logic [7:0] r = 4; always_ff @(posedge clk) begin r <= r / n; o <= r % n; end endmodule
module t_ph(input clk, input [7:0] a, output logic [7:0] o); wire [15:0] k = 16'hf731; always_ff @(posedge clk iff k[14 +: 4] == 3) o <= a; endmodule
module t_pi(input clk, input [7:0] a, output logic [7:0] o); wire [15:0] k = 16'hf731; wire r = k[16]; always_ff @(posedge clk or posedge r) if (r) o <= 0; else o <= a; endmodule
module t_pj(input clk, input [7:0] a, output logic [7:0] o); wire [15:0] k = 16'hf731; always_ff @(posedge clk) if (a[0]) o <= k[15:14] ** k[17:16]; else o <= a << k[17:15]; endmodule
module t_pk(input clk, input [7:0] a, output logic [7:0] o); typedef struct packed { logic [3:0] h, l; } s; wire s k = 8'hf3; wire [2:0] n = 3; assign o = k.h[n +: 4] + a; endmodule
