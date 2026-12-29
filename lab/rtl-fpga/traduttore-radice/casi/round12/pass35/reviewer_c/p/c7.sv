module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] l1, l2; always_latch if (!clk) l1 = a; always_latch if (clk) l2 = l1; assign y = l2; endmodule
