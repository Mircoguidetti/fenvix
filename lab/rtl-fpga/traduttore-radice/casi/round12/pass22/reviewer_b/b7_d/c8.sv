module t(input clk, input [3:0] a, output reg [3:0] y, output [3:0] z); always @(negedge clk or posedge clk) y<=y+a; assign z=clk?y:a; endmodule
