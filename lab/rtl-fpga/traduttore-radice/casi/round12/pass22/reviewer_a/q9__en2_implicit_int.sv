// en2 implicit int
module t(input [7:0] a, output [31:0] g, h); enum {A = -1, B, C = 5, D} x; always_comb x = a[0] ? A : D; assign g = x >>> 1; assign h = a[0] ? '1 : 3; endmodule
