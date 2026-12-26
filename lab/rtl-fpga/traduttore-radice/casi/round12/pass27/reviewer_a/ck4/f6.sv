module f6(input clk, c2, input [7:0] d, output logic [7:0] q, r); wire t = clk & c2; assign q = t; logic [7:0] m [4]; always_latch if (clk) m[d[1:0]] = d; assign r = m[1]; endmodule
