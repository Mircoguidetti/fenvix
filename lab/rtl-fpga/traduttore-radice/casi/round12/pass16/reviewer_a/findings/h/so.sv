module t_b1(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] m [4]; always_comb for (int i = 0; i < 4; i++) m[i] = a + i; assign o = m[a[1:0]]; endmodule
module t_b2(input clk, input [7:0] a, output logic [7:0] o); logic m [2]; always_comb begin m[0] = a[0]; m[1] = a[1]; end assign o = m[a[2]]; endmodule
module t_b3(input clk, input [7:0] a, output logic [7:0] o); always_comb begin o = 0; o[a[2:0]] = 1; end endmodule
module t_b4(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] m [4]; always_latch if (!clk) m[a[1:0]] = a; assign o = m[a[3:2]]; endmodule
module t_b5(input clk, input [7:0] a, output logic [7:0] o); always_latch if (clk) o[a[2:0]] = a[7]; endmodule
module t_b6(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] m [4]; always_comb begin m = '{default: 0}; m[a[1:0]] = a; end assign o = m[a[3:2]]; endmodule
module t_b7(input clk, input [7:0] a, output logic [7:0] o); logic [3:0][7:0] m; always_comb for (int i = 0; i < 4; i++) m[i] = a + i; assign o = m[a[1:0]]; endmodule
module t_b8(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] g, b; always_comb begin b[7] = a[7]; for (int i = 6; i >= 0; i--) b[i] = b[i+1] ^ a[i]; end assign o = b; endmodule
module t_b9(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] s [3]; always_comb begin s[0] = a; for (int i = 1; i < 3; i++) s[i] = s[i-1] << 1; end assign o = s[2]; endmodule
module t_ba(input clk, input [7:0] a, output logic [7:0] o); struct packed {logic [3:0] h, l;} s; always_comb begin s.h = a[3:0]; s.l = s.h + 1; end assign o = s; endmodule
module t_bb(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] t; always_comb begin if (a[0]) t = a; if (!a[0]) t = ~a; o = t; end endmodule
module t_bc(input clk, input [7:0] a, output logic [7:0] o); logic m [2] = '{1, 1}; always_comb begin m[0] = a[0]; m[1] = a[1]; end assign o = m[a[2]]; endmodule
module t_bd(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] t; always_comb begin case (a[1:0]) 0: t = 1; 1: t = 2; 2: t = 3; 3: t = 4; endcase o = t + 1; end endmodule
module t_be(input clk, input [7:0] a, output logic [7:0] o); integer i; always @* begin o = 0; for (i = 0; i < 8; i = i + 1) if (a[i]) o = i; end endmodule
module t_bf(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] m [4]; always_latch if (!clk) begin for (int i = 0; i < 4; i++) if (a[1:0] == i) m[i] = a; end assign o = m[a[3:2]]; endmodule
