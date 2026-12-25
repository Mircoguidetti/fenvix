module t_2(input clk, input [7:0] a, output logic [7:0] o); wire k = 1; logic [7:0] q; always_latch if (k & clk) q = a; assign o = q; endmodule
