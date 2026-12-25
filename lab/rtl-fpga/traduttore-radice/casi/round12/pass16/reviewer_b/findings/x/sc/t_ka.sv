module t_ka(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] q = 3; always @(*) if (0) q = a; assign y = q ^ a; endmodule
