module oa1(input clk, input [1:0] i, j, input [7:0] d, input we, output logic [7:0] y); logic [7:0] m [4]; always_latch if (we) m[i] = d; assign y = m[j]; endmodule
