module z_on_output(input clk, input a, input [3:0] x, output [3:0] y); reg [3:0] q; always @(posedge clk) q <= x; assign y = a ? q : 4'bz1z1; endmodule
