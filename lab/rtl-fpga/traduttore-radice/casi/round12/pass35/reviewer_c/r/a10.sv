module t(input clk, input [3:0] a, output logic [3:0] y); logic [7:0] m; always_ff @(posedge clk) m <= {m, a}; assign y = m[7:4] - m[3:0]; endmodule
