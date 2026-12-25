module t_1(input clk, input [7:0] a, input [1:0] r, output logic [7:0] o); logic [7:0] m [1:4]; always_ff @(posedge clk) for (int i = 0; i < 4; i++) m[i] <= a + i; assign o = m[r + 3'd1]; endmodule
