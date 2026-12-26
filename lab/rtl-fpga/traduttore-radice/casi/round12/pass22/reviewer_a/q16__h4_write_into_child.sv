// h4 write into child
module c(output [7:0] o); logic [7:0] k; assign o = k + 1; endmodule
module t(input [7:0] a, output [7:0] g, h); c u(g); assign u.k = a; assign h = a + 1; endmodule
