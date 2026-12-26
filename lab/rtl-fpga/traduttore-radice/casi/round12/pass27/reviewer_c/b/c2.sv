module top(input clk, input clk2, input [3:0] a, input [1:0] i, output logic [3:0] y);
 logic [3:0] m [64]; always_ff @(posedge clk) if (clk2) m[{a,i}] <= a; assign y = m[{i,a}];
endmodule
