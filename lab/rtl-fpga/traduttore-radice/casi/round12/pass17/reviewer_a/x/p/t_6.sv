module t_6(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] t [8]; initial for (int i = 0; i <= 8; i++) t[i] = i + 1; assign o = t[a[2:0]]; endmodule
