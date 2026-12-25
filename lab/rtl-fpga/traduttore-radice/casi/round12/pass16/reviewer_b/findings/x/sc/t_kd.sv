module t_kd(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] q = 3; wire k = 1; always @(k or a) q = k ? a : q; assign y = q; endmodule
