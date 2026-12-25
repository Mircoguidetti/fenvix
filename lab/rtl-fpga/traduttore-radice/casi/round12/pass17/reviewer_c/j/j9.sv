module t(input clk, input [4:0] i, input [2:0] j, k, input [7:0] d, output logic [7:0] o); logic [7:0] m [16]; always_ff @(posedge clk) m[(j + k) + (i ? 16 : 0)] <= d; assign o = m[j]; endmodule
