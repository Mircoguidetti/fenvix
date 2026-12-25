module nn_wand_whole(input clk, input [79:0] a, b, c, output [79:0] q); wand [79:0] w; assign w = a; assign w = b | c; assign w = ~c; assign q = w; endmodule
