// gc5 ternary of different width/sign in param
module t(input [7:0] a, output [31:0] g, h); localparam signed [7:0] K = -1; localparam int P = 1 ? K : 8'd0; assign g = P; assign h = 255; endmodule
