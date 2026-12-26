// na3 nonansi expr port
module sub(.x(a[3:0]), .y(a[7:4]), q); input [7:0] a; output [7:0] q; assign q = a; endmodule
module t(input [7:0] a, output [7:0] g, h); sub u(.x(a[7:4]), .y(a[3:0]), .q(g)); assign h = {a[3:0], a[7:4]}; endmodule
