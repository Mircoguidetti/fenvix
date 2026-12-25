module t_b1(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] m [4]; always_comb for (int i = 0; i < 4; i++) m[i] = a + i; assign o = m[a[1:0]]; endmodule
