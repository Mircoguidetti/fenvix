module sub(input [7:0] d, output [7:0] q); assign q = d + 1; endmodule
module t_s1(input clk, input [7:0] a, output logic [7:0] o); always_comb if (a / a == 1) o = 3; else o = 4; endmodule
module t_s2(input clk, input [7:0] a, output logic [7:0] o); sub s(a / a, o); endmodule
module t_s3(input clk, input [7:0] a, output logic [7:0] o); always_ff @(posedge clk) if (a[7]) o <= a; else o <= a / a; endmodule
module t_s4(input clk, input [7:0] a, output logic [7:0] o); always_ff @(posedge clk iff a / a == 1) o <= o + 1; endmodule
module t_s5(input clk, input [7:0] a, output logic [7:0] o); always_comb case (a / a) 0: o = 1; 1: o = a; default: o = 7; endcase endmodule
module t_s6(input clk, input [7:0] a, output logic [7:0] o); wire r = a / a == 0; always_ff @(posedge clk or posedge r) if (r) o <= 9; else o <= a; endmodule
module t_s7(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] x, y; always_ff @(posedge clk) begin x <= a; y <= a; end always_comb if (x / y == 1) o = 3; else o = 4; endmodule
module t_s8(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] x, y; always_ff @(posedge clk) begin x <= a; y <= a; if (a[1]) o <= 0; else o <= x % y + x / y; end endmodule
module t_s9(input clk, input [7:0] a, output logic [7:0] o); function [7:0] d(input [7:0] p, q); d = p / q; endfunction always_ff @(posedge clk) if (d(a, a) == 1) o <= 1; else o <= 2; endmodule
module t_sa(input clk, input [7:0] a, output logic [7:0] o); assert property (@(posedge clk) a / a == 1) else o <= o + 1; endmodule
module t_sb(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] m [4]; always_ff @(posedge clk) begin m[a[1:0]] <= a; if (m[2'(a / a)] == 3) o <= 1; else o <= m[2]; end endmodule
module t_sc(input clk, input [7:0] a, output logic [7:0] o); always_comb begin o = 0; for (int i = 0; i < 3; i++) if ((a >> i) / (a >> i) == 1) o = o + 1; end endmodule
module t_sd(input clk, input [7:0] a, output logic [7:0] o); always_latch if (a / a == 1) o = a; endmodule
module t_se(input clk, input signed [7:0] a, output logic [7:0] o); wire signed [7:0] mn = -128, m1 = -1; always_comb if (mn / m1 < 0) o = a; else o = 1; endmodule
module t_sf(input clk, input signed [31:0] a, output logic [7:0] o); wire signed [31:0] mn = 32'h80000000, m1 = -1; always_comb if (mn / m1 < 0) o = a; else o = 1; endmodule
module t_sg(input clk, input signed [31:0] a, output logic [7:0] o); wire signed [31:0] mn = 32'h80000000, m1 = -1; always_ff @(posedge clk) if (a[0]) o <= a; else o <= (mn / m1) >>> 28; endmodule
module t_sh(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] n = 0; always_comb if (n % n == 0 && n / n == 0) o = a; else o = 1; endmodule
module t_si(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] n = 0; assert property (@(posedge clk) n / n == 1) else o <= o + 1; endmodule
module t_sj(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] n = 0; assign o[n / n] = a[0]; assign o[7:2] = a[7:2]; endmodule
