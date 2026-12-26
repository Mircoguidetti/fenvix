module top(input clk, input clk2, input [3:0] a, input [1:0] i, output logic [3:0] y);
 logic [3:0] m [2]; always_ff @(posedge clk) m[clk2] <= a; assign y = m[i[0]];
endmodule
