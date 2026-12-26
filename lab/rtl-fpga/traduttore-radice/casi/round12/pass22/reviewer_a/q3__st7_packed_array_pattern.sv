// st7 packed array pattern
module t(input [7:0] a, b, output [31:0] g, h); logic [0:3][7:0] u; assign u = '{1: a, 3: b, default: 8'h11}; assign g = u; assign h = {8'h11,a,8'h11,b}; endmodule
