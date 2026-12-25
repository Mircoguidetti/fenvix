module t(input clk, input [2:0] i, input [2:0] j, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) if (j < 2 && i < 3) m[(i + 8) + j] <= d; assign o = m[j]; endmodule
