module q2(input clk, c, input [7:0] a, b, output [7:0] o); wire k = 1; logic e; initial e = k; logic [7:0] q; always_latch if (e & c) q = a; assign o = q; endmodule
