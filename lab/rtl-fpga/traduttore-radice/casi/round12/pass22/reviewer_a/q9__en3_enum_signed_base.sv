// en3 enum signed base
module t(input [7:0] a, output [31:0] g, h); typedef enum logic signed [2:0] {A = -1, B = 1, C = -4} e; e x; always_comb x = a[0] ? A : a[1] ? B : C; assign g = x; assign h = a[0] ? '1 : a[1] ? 1 : -4; endmodule
