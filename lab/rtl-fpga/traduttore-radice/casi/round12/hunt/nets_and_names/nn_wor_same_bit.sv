module nn_wor_same_bit(input clk, input a, b, c, output [1:0] q); wor [1:0] w; assign w[0] = a; assign w[0] = b; assign w[1] = c; assign w[1] = a; assign q = w; endmodule
