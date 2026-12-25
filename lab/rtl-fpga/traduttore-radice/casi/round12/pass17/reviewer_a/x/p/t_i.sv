module t_i(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] m [1:4]; always_ff @(posedge clk) for (int i = 0; i < 4; i++) m[i] <= a + i; assign o = m[1] ^ m[2] ^ m[3] ^ m[4]; endmodule
