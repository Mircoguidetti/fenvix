// t7 type(a)' for a port in genif
module t(input [7:0] a, output [7:0] g, h); if (type(a)'(9'h101) == 1) assign g = a; else assign g = 0; assign h = a; endmodule
