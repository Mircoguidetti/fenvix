// na4 concat port
module sub({a, b}, q); input [3:0] a, b; output [7:0] q; assign q = {b, a}; endmodule
module t(input [7:0] a, output [7:0] g, h); sub u(a, g); assign h = {a[3:0], a[7:4]}; endmodule
