module top(input clk, input [7:0] a, output logic [7:0] y, output [8:0] z); always_ff @(posedge clk) y <= a; assign z = {y, clk}; endmodule
