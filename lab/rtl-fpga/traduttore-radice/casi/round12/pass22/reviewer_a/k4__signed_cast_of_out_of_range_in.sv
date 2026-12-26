// signed cast of out of range in constant
module t(input [7:0] a, output [31:0] g, h); localparam byte B = 200; localparam int P = B >>> 1; assign g = P; assign h = -28; endmodule
