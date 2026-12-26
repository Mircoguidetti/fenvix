// w7 pow const base
module t(input [7:0] a, output [79:0] g, h, g1, h1); assign g = 2 ** a; assign h = a < 80 ? 80'd1 << a : 0; assign g1 = 80'd3 ** a[4:0]; logic [79:0] r; always_comb begin r = 1; for (int i = 0; i < 31; i++) if (i < a[4:0]) r = r * 3; end assign h1 = r; endmodule
