// tr1 tri1
module t(input [7:0] a, output [7:0] g, h); tri1 x; bufif1 (x, a[1], a[0]); tri0 y; bufif1 (y, a[1], a[0]); assign g = {x, y}; assign h = a[0] ? {a[1], a[1]} : 2'b10; endmodule
