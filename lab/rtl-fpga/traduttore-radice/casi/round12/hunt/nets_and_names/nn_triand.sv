module nn_triand(input clk, input [3:0] a, b, output [3:0] q, r); triand [3:0] w; trior [3:0] v; assign w = a, w = b; assign v = a, v = b; assign q = w; assign r = v; endmodule
