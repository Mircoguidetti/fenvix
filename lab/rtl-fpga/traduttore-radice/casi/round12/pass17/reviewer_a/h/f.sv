module t_1(input clk, input [1:0] p, q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(32'(p) << 3) + q + r] <= d; assign o = m[q]; endmodule
module t_2(input clk, input [5:0] p, input [1:0] q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(p << 3) + q + r] <= d; assign o = m[q]; endmodule
module t_3(input clk, input [5:0] p, input [1:0] q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(p << 3) | q | r] <= d; assign o = m[q]; endmodule
module t_4(input clk, input [5:0] p, input [1:0] q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(p * 8) + q + r] <= d; assign o = m[q]; endmodule
module t_5(input clk, input [5:0] p, input [1:0] q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[6'(p * 6'd8) + q + r] <= d; assign o = m[q]; endmodule
module t_6(input clk, input [5:0] p, input [1:0] q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; localparam [5:0] B = 8; always_ff @(posedge clk) m[p * B + q + r] <= d; assign o = m[q]; endmodule
module t_7(input clk, input [5:0] p, input [1:0] q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; localparam [5:0] B = 8; always_ff @(posedge clk) m[B + q + r] <= d; assign o = m[q]; endmodule
module t_8(input clk, input s, input [1:0] q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; localparam [5:0] B = 8; always_ff @(posedge clk) if (s) m[B + q + r] <= d; assign o = m[q]; endmodule
module t_9(input clk, input s, input [1:0] q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(q + r + 4'd8) + (s ? 4'd8 : 4'd0)] <= d; assign o = m[q]; endmodule
module t_a(input clk, input [5:0] a, input [1:0] q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[{a[5:3], 3'd0} + q + {4'd0, r}] <= d; assign o = m[q]; endmodule
module t_b(input clk, input [5:0] a, input [1:0] q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[a - a[2:0] + q + r] <= d; assign o = m[q]; endmodule
module t_c(input clk, input [5:0] a, input [1:0] q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(a & 6'h38) + (q & r)] <= d; assign o = m[q]; endmodule
module t_d(input clk, input [5:0] a, input [1:0] q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(a & 6'h38) | (q & r) | r] <= d; assign o = m[q]; endmodule
module t_e(input clk, input [5:0] a, input [1:0] q, r, input [7:0] d, output logic [31:0] o);always_ff @(posedge clk) o[(a << 5) + (q << 3) + {r, 1'b0} +: 2] <= d[1:0]; endmodule
module t_f(input clk, input [5:0] a, input [1:0] q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[((a >> 3) << 3) + q + r] <= d; assign o = m[q]; endmodule
module t_g(input clk, input [5:0] a, input [1:0] q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(~a & 6'h38) + (~q & r) + q] <= d; assign o = m[q]; endmodule
