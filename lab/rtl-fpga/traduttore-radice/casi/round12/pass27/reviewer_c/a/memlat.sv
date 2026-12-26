module top(input clk, input clk2, input [1:0] i, input [1:0] j, input [3:0] a, output [3:0] y, output logic [3:0] z);
 logic [3:0] m [4]; always_latch if (clk2) m[i] = a; assign y = m[j]; always_ff @(posedge clk) z <= m[j];
endmodule
