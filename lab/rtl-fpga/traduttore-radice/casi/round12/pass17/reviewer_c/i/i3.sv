module t(input clk, input [1:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] m [4]; always_ff @(posedge clk) if (i == 0 && j == 1) m[i + 4 + j] <= d; assign o = m[j]; endmodule
