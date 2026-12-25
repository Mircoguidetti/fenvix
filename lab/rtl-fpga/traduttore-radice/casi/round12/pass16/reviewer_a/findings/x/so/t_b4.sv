module t_b4(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] m [4]; always_latch if (!clk) m[a[1:0]] = a; assign o = m[a[3:2]]; endmodule
