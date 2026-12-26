// pz15 two instances with near real
module sub #(parameter real N = 0.0)(input [7:0] a, output [15:0] o); localparam int M = N * 1.0e9; assign o = a + M; endmodule
module t(input [7:0] a, output [15:0] g, h, g1, h1); sub #(1.0e-9) u(a, g); assign h = a + 1; sub #(9.0e-9) v(a, g1); assign h1 = a + 9; endmodule
