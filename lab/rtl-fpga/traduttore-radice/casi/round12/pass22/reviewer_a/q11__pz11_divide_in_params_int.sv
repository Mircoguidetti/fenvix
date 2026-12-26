// pz11 divide in params int
module sub #(parameter N = 1.0)(input [7:0] a, output [15:0] o); localparam int M = N / 2; assign o = a + M; endmodule
module t(input [7:0] a, output [15:0] g, h); sub #(5) u(a, g); assign h = a + 2; endmodule
