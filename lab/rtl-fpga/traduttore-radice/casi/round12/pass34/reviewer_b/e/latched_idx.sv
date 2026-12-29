module t(input logic clk, input logic [2:0] i, input logic [7:0] d, input logic e, output logic [7:0] y); logic [7:0] m [8]; always_latch if (!clk && e) m[i] = d; assign y = m[7 - i]; endmodule
