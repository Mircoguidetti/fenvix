module t_1(input clk, input [7:0] a, input [1:0] r, output logic [7:0] o); logic [7:0] m [1:4]; always_ff @(posedge clk) for (int i = 0; i < 4; i++) m[i] <= a + i; assign o = m[r + 3'd1]; endmodule
module t_2(input clk, input [7:0] a, input [2:0] w, input [1:0] r, output logic [7:0] o); logic [7:0] m [1:4]; always_ff @(posedge clk) m[w] <= a; assign o = m[r + 3'd1]; endmodule
module t_3(input clk, input [7:0] a, input [1:0] w, input [1:0] r, output logic [7:0] o); logic [7:0] m [1:4]; always_ff @(posedge clk) m[w] <= a; assign o = m[r + 3'd1]; endmodule
module t_4(input clk, input a, input [1:0] w, output logic [4:1] o); always_ff @(posedge clk) o[w] <= a; endmodule
module t_5(input clk, input a, input [2:0] w, output logic [8:1] o); always_ff @(posedge clk) o[w] <= a; endmodule
module t_6(input clk, input [7:0] a, input [1:0] w, output logic [4:1][7:0] o); always_ff @(posedge clk) o[w] <= a; endmodule
module t_7(input clk, input [7:0] a, input [3:0] w, input [1:0] r, output logic [7:0] o); logic [7:0] m [4:7]; always_ff @(posedge clk) m[w] <= a; assign o = m[{1'b1, r}]; endmodule
module t_8(input clk, input a, input [2:0] w, output logic [7:4] o); always_ff @(posedge clk) o[w] <= a; endmodule
module t_9(input clk, input a, input [1:0] w, output logic [4:1] o); always_comb begin o = 0; for (int i = 0; i < 4; i++) if (i == w) o[i] = a; end endmodule
module t_a(input clk, input [7:0] a, input [1:0] r, output logic [7:0] o); logic [7:0] m [1:4]; always_ff @(posedge clk) begin m[1] <= a; for (int i = 1; i < 4; i++) m[i] <= m[i-1]; end assign o = m[r + 3'd1]; endmodule
module t_b(input clk, input [7:0] a, input [1:0] r, output logic [7:0] o); logic [7:0] m [1:4]; always_ff @(posedge clk) for (int i = 1; i <= 4; i++) m[i-1] <= a + i; assign o = m[r + 3'd1]; endmodule
