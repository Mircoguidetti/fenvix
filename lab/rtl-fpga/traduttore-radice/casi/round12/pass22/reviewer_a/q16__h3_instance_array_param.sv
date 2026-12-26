// h3 instance array param
module c #(parameter P=1)(input [7:0] d, output [7:0] o); assign o = d + P; wire [7:0] k = d * P; endmodule
module t(input [15:0] a, output [15:0] g, h, g1, h1); c #(3) u[1:0](a, g); assign h = {a[15:8] + 8'd3, a[7:0] + 8'd3}; assign g1 = u[1].k + u[0].k; assign h1 = 8'(a[15:8] * 3) + 8'(a[7:0] * 3); endmodule
