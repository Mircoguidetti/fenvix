module t_b7(input clk, input [7:0] a, output logic [7:0] o); logic [3:0][7:0] m; always_comb for (int i = 0; i < 4; i++) m[i] = a + i; assign o = m[a[1:0]]; endmodule
