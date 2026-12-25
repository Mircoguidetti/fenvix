module t(input clk, input [1:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] m [4]; always_ff @(posedge clk) m[(i + 4) + (j + 0)] <= d; assign o = m[j]; endmodule
