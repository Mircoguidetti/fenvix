module t(input clk, input [3:0] a, input [1:0] i, output logic [3:0] y); logic [3:0] m[4]; always_latch if (clk) m[i] = a; assign y = m[a[1:0]]; endmodule
