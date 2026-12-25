module drv(input [7:0] d, output [7:0] q); assign q = d; endmodule
module drvc(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) q <= d; endmodule
module t_w1(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) {m[p+1], o} <= {d, m[p]}; endmodule
module t_w2(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) begin m[p+1]++; o <= m[p]; end endmodule
module t_w3(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) begin m[p+1] += d; o <= m[p]; end endmodule
module t_w4(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; task automatic s(output logic [7:0] x); x = d; endtask always @(posedge clk) begin s(m[p+1]); o <= m[p]; end endmodule
module t_w5(input clk, input [2:0] p, input d, output logic [7:0] o); always_ff @(posedge clk) o[p+1] <= d; endmodule
module t_w6(input clk, input [2:0] p, input d, output logic [7:0] o); always_ff @(posedge clk) o[p+1 +: 1] <= d; endmodule
module t_w7(input clk, input [1:0] p, input [1:0] d, output logic [7:0] o); logic [3:0][1:0] m; always_ff @(posedge clk) m[p+1] <= d; assign o = m; endmodule
module t_w8(input clk, input [1:0] p, input [1:0] d, output logic [7:0] o); always_ff @(posedge clk) o[(p+1)*2 +: 2] <= d; endmodule
module t_w9(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_comb begin m = '{default:0}; m[p - 1] = d; end assign o = m[7]; endmodule
module t_w10(input clk, input [2:0] p, q, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[p+q] <= d; assign o = m[p]; endmodule
module t_w11(input clk, input [2:0] p, q, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; wire [3:0] i = p + q; always_ff @(posedge clk) m[i] <= d; assign o = m[p]; endmodule
module t_w12(input clk, input [2:0] p, q, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; int i; always_ff @(posedge clk) begin i = p + 1; m[i] <= d; end assign o = m[p]; endmodule
module t_w13(input clk, input [2:0] p, q, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; function automatic int nx(input int x); return x + 1; endfunction always_ff @(posedge clk) begin m[nx(p)] <= d; end assign o = m[p]; endmodule
module t_w14(input clk, input [1:0] p, q, input [7:0] d, output logic [7:0] o); logic [7:0] m [4][4]; always_ff @(posedge clk) begin m[p+1][q] <= d; end assign o = m[p][q]; endmodule
module t_w15(input clk, input [1:0] p, q, input [7:0] d, output logic [7:0] o); typedef struct {logic [7:0] a [4]; logic v;} s_t; logic [7:0] m [3:0]; s_t s; always_ff @(posedge clk) begin s.a[p+1] <= d; end assign o = s.a[p]; endmodule
module t_w16(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m [1:8]; always_ff @(posedge clk) m[p] <= d; assign o = m[p]; endmodule
module t_w17(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m [4:11]; always_ff @(posedge clk) m[p] <= d; assign o = m[p+4]; endmodule
module t_w18(input clk, input [3:0] p, input d, output logic [11:4] o); always_ff @(posedge clk) o[p] <= d; endmodule
module t_w19(input clk, input [1:0] p, input d, output logic [0:3] o); always_ff @(posedge clk) o[p+1] <= d; endmodule
module t_w20(input clk, input [1:0] p, input d, output logic [4:1] o); always_ff @(posedge clk) o[p] <= d; endmodule
module t_w21(input clk, input [1:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m [4:1]; always_ff @(posedge clk) m[p] <= d; assign o = m[4]; endmodule
module t_w22(input clk, input [1:0] p, input [7:0] d, output logic [7:0] o); logic [4:1][7:0] m; always_ff @(posedge clk) m[p] <= d; assign o = m[4]; endmodule
module t_w23(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) if (p != 7) m[p+1] <= d; assign o = m[p]; endmodule
module t_w24(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) for (int i = 0; i < 8; i++) m[i + p] <= d + i; assign o = m[p]; endmodule
