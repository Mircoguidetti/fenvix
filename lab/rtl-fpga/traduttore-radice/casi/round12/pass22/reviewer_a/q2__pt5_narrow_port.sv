// pt5 narrow port
module sub(input [3:0] p, output [3:0] o); assign o = p; endmodule
module t(input [7:0] a, output [7:0] g, h); sub u(a + 8'd3, g[3:0]); assign g[7:4] = 0; assign h = {4'b0, 4'(a + 3)}; endmodule
