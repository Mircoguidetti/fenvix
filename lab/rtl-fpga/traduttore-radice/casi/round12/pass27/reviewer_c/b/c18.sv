module top(input clk, input clk2, input [3:0] a, output logic [3:0] y, output [3:0] z);
 always @(clk) y = a; assign z = y ^ {4{clk2}};
endmodule
