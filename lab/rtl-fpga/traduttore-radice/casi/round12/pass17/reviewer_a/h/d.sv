module t_sh1(input clk, input [1:0] bank, input [3:0] col, input [7:0] d, input [3:0] ra, output logic [7:0] o); logic [7:0] m [16]; always_ff @(posedge clk) for (int i = 0; i < 2; i++) m[(bank << 4) + i + col[2:0]] <= d; assign o = m[ra]; endmodule
module t_sh2(input clk, input [1:0] bank, input [2:0] col, input [2:0] off, input [7:0] d, input [3:0] ra, output logic [7:0] o); localparam W = 4; logic [7:0] m [2**W]; always_ff @(posedge clk) m[(bank << W) + col + off] <= d; assign o = m[ra]; endmodule
module t_sh3(input clk, input [1:0] bank, input [2:0] col, input [2:0] off, input d, output logic [15:0] o); always_ff @(posedge clk) o[(bank << 4) + col + off] <= d; endmodule
module t_sh4(input clk, input [1:0] bank, input [2:0] col, input [2:0] off, input d, output logic [15:0] o); always_ff @(posedge clk) o[bank * 16 + col + off] <= d; endmodule
module t_sh5(input clk, input [1:0] p, q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(p + 5) * 8 + q] <= d; assign o = m[q]; endmodule
module t_sh6(input clk, input [2:0] p, q, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) if (p < 7) m[((p - 1) << 3) + q - p] <= d; assign o = m[q]; endmodule
module t_or3(input clk, input [2:0] p, q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(p << 3) | q | r] <= d; assign o = m[q]; endmodule
module t_xo(input clk, input [2:0] p, q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(p << 3) ^ q ^ r] <= d; assign o = m[q]; endmodule
module t_an(input clk, input [4:0] p, input [2:0] q, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(p & 5'h1f) & (p | 5'h18)] <= d; assign o = m[q]; endmodule
module t_an2(input clk, input [4:0] p, input [2:0] q, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(p | 5'h8) & 5'hf] <= d; assign o = m[q]; endmodule
module t_co(input clk, input s, u, input [2:0] q, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[s ? (u ? 8 : 16) : (u ? q : 3)] <= d; assign o = m[q]; endmodule
module t_co2(input clk, input s, u, input [2:0] q, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(s ? 8 : 16) + (u ? q : 3)] <= d; assign o = m[q]; endmodule
module t_co3(input clk, input s, u, input [2:0] q, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(s ? 8 : 0) + (u ? q : 3)] <= d; assign o = m[q]; endmodule
module t_sg(input clk, input signed [3:0] p, input [2:0] q, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) if (p != -1) m[p + 1] <= d; assign o = m[q]; endmodule
module t_lp(input clk, input [2:0] q, input [7:0] d, input s, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) for (int i = 0; i < 8; i++) if (s) m[i + 1] <= d + i; assign o = m[q]; endmodule
module t_lp2(input clk, input [2:0] q, input [7:0] d, input s, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) for (int i = 7; i >= 0; i--) m[i - 1] <= d + i; assign o = m[q]; endmodule
module t_lp3(input clk, input [2:0] q, input [7:0] d, input s, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) for (int i = 0; i != 9; i += 3) m[i + 2] <= d + i; assign o = m[q]; endmodule
module t_lp4(input clk, input [2:0] q, input [7:0] d, input s, output logic [7:0] o); logic [7:0] m [8]; int i; always_ff @(posedge clk) begin i = 0; while (i < 9) begin m[i] <= d + i; i = i + 1; end end assign o = m[q]; endmodule
module t_lp5(input clk, input [2:0] q, input [7:0] d, input s, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) for (int i = 0; i < 4; i++) for (int j = 0; j <= i; j++) m[i * 2 + j] <= d + i; assign o = m[q]; endmodule
module t_fn(input clk, input [2:0] q, input [3:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; function automatic [3:0] nx(input [3:0] x); return x + 1; endfunction always_ff @(posedge clk) m[nx(p)] <= d; assign o = m[q]; endmodule
module t_2d(input clk, input [1:0] q, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m [4][4]; always_ff @(posedge clk) m[q][p + 1] <= d; assign o = m[q][p[1:0]]; endmodule
module t_pk(input clk, input [1:0] q, input [2:0] p, input [7:0] d, output logic [3:0][7:0] o); always_ff @(posedge clk) o[p + q] <= d; endmodule
module t_pk2(input clk, input [1:0] q, input [2:0] p, input [7:0] d, output logic [31:0] o); always_ff @(posedge clk) o[(p << 3) + (q << 5) +: 8] <= d; endmodule
module t_pk3(input clk, input [1:0] q, input [2:0] p, input [7:0] d, output logic [31:0] o); always_ff @(posedge clk) o[8 * (p + q) +: 8] <= d; endmodule
