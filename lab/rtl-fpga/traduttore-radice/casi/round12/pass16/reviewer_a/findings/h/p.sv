module t_s1(input clk, input [2:0] i, input [7:0] d, output logic [31:0] v); always_ff @(posedge clk) v[{i, 3'b0} +: 8] <= d; endmodule
module t_s2(input clk, input [2:0] i, input [7:0] d, output logic [31:0] v); always_ff @(posedge clk) v[i*8 +: 8] <= d; endmodule
module t_s3(input clk, input [2:0] i, input [7:0] d, output logic [31:0] v); always_comb begin v = 0; v[i*8 +: 8] = d; end endmodule
module t_s4(input clk, input [4:0] i, input [7:0] d, output logic [31:0] v); always_ff @(posedge clk) v[i +: 8] <= d; endmodule
module t_s5(input clk, input [2:0] i, input [7:0] d, output logic [31:0] v); always_ff @(posedge clk) v[i*8+7 -: 8] <= d; endmodule
module t_s6(input clk, input [2:0] i, input [7:0] d, output logic [7:0] o); logic [7:0] m [2][3]; always_ff @(posedge clk) m[i[2:1]][i[0]] <= d; assign o = m[0][0] ^ m[1][1]; endmodule
module t_s7(input clk, input [2:0] i, input [7:0] d, output logic [7:0] o); logic [7:0] m [4]; always_ff @(posedge clk) for (int k = 0; k < 2; k++) m[i + k] <= d + k; assign o = m[0] ^ m[1]; endmodule
module t_s8(input clk, input [2:0] i, input [7:0] d, output logic [7:0] o); logic [7:0] m [4]; task wr(input [2:0] a, input [7:0] x); m[a] <= x; endtask always_ff @(posedge clk) wr(i, d); assign o = m[0] ^ m[1]; endmodule
module t_s9(input clk, input [2:0] i, input [7:0] d, output logic [7:0] o); logic [7:0] m [4]; logic [2:0] p; always_ff @(posedge clk) begin p <= p + 1; m[p] <= d; end assign o = m[0] ^ m[1]; endmodule
module t_sa(input clk, input [2:0] i, input [7:0] d, output logic [7:0] o); logic [7:0] m [4:7]; always_ff @(posedge clk) m[i] <= d; assign o = m[4] ^ m[5]; endmodule
module t_sb(input clk, input [2:0] i, input [7:0] d, output logic [7:0] o); logic [7:0] m [1:4]; always_ff @(posedge clk) m[i] <= d; assign o = m[1] ^ m[4]; endmodule
module t_sc(input clk, input [2:0] i, input [7:0] d, output logic [4:1] o); always_ff @(posedge clk) o[i] <= d[0]; endmodule
module t_sd(input clk, input [2:0] i, input [7:0] d, output logic [7:0] o); logic [7:0] m [4]; assign o = m[i]; always_ff @(posedge clk) m[i[1:0]] <= d; endmodule
module t_se(input clk, input [2:0] i, input [7:0] d, output logic [3:0] o); assign o = d[i +: 4]; endmodule
module t_sf(input clk, input [2:0] i, input [7:0] d, output logic [3:0] o); logic [7:0] m [4]; always_ff @(posedge clk) m[i][3:0] <= d; assign o = m[0]; endmodule
module t_sg(input clk, input [2:0] i, input d, output logic [3:0] o); always_ff @(posedge clk) begin o <= 0; o[i] <= d; end endmodule
module t_sh(input clk, input [2:0] i, input d, output logic [3:0] o); always_comb begin o = 0; if (d) o[i] = 1; end endmodule
module t_si(input clk, input [2:0] i, input [7:0] d, output logic [3:0][7:0] o); always_ff @(posedge clk) o[i] <= d; endmodule
module t_sj(input clk, input [1:0] i, input [7:0] d, output logic [2:0][7:0] o); always_ff @(posedge clk) o[i] <= d; endmodule
module t_sk(input clk, input [2:0] i, input [7:0] d, output logic [7:0] o); logic [7:0] m [4]; always_ff @(posedge clk) {m[i], o} <= {d, o}; endmodule
module t_sl(input clk, input [2:0] i, input [7:0] d, output logic [7:0] o); logic [7:0] m [4]; always_ff @(posedge clk) m[i]++; assign o = m[0]; endmodule
module t_sm(input clk, input [2:0] i, input [7:0] d, output logic [7:0] o); logic [7:0] m [4]; always_ff @(posedge clk) m[i] <= m[i] + d; assign o = m[0]; endmodule
