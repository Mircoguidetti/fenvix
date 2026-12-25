module t_1(input clk, input [2:0] p, input [7:0] d, output logic [31:0] o); always_ff @(posedge clk) o[(p << 3) +: 8] <= d; endmodule
module t_2(input clk, input [2:0] p, input [7:0] d, output logic [31:0] o); always_ff @(posedge clk) o[p * 8 +: 8] <= d; endmodule
module t_3(input clk, input [2:0] p, input [7:0] d, output logic [31:0] o); always_ff @(posedge clk) o[{p, 3'b0} +: 8] <= d; endmodule
module t_4(input clk, input [2:0] p, input [1:0] q, input [7:0] d, output logic [31:0] o); always_ff @(posedge clk) o[(q << 5) + p +: 8] <= d; endmodule
module t_5(input clk, input [3:0] p, input [1:0] q, input [7:0] d, input [2:0] r, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[p << 1] <= d; assign o = m[r]; endmodule
module t_6(input clk, input [2:0] p, input [1:0] q, input [7:0] d, input [2:0] r, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[p << q] <= d; assign o = m[r]; endmodule
module t_7(input clk, input [2:0] p, input [1:0] q, input [7:0] d, input [2:0] r, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[p << 2] <= d; assign o = m[r]; endmodule
module t_8(input clk, input [1:0] p, input [1:0] q, input [7:0] d, input [2:0] r, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(p << 2) + q] <= d; assign o = m[r]; endmodule
module t_9(input clk, input [2:0] p, input [1:0] q, input [7:0] d, input [2:0] r, output logic [7:0] o); logic [7:0] m [16]; always_ff @(posedge clk) m[(p << 2) + q + r] <= d; assign o = m[r]; endmodule
module t_a(input clk, input [2:0] p, input [1:0] q, input [7:0] d, input [2:0] r, output logic [7:0] o); logic [7:0] m [16]; always_ff @(posedge clk) m[(p << 2) + q] <= d; assign o = m[r]; endmodule
module t_b(input clk, input [2:0] p, input [1:0] q, input [7:0] d, input [2:0] r, output logic [7:0] o); logic [7:0] m [16]; always_ff @(posedge clk) m[(p << 2) | q] <= d; assign o = m[r]; endmodule
module t_c(input clk, input [2:0] p, input [1:0] q, input [7:0] d, input [2:0] r, output logic [7:0] o); logic [7:0] m [16]; always_ff @(posedge clk) m[p * 4 + q] <= d; assign o = m[r]; endmodule
module t_d(input clk, input [2:0] p, input [1:0] q, input [7:0] d, input [2:0] r, output logic [7:0] o); logic [7:0] m [16]; always_ff @(posedge clk) m[{p, 2'b0} + r] <= d; assign o = m[r]; endmodule
