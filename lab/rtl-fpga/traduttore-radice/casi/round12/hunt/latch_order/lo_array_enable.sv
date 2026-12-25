module lo_array_enable(input clk, input we, input [1:0] a, input [7:0] d, input [1:0] i, output logic [7:0] y); logic [7:0] m[4]; always_latch if (we) m[a] = d; assign y = m[i]; endmodule
