// pz13 real default, override equals, two instances
module sub #(parameter N = 5)(input [7:0] a, output [15:0] o); localparam int M = N / 2; assign o = a + M; endmodule
module t(input [7:0] a, output [15:0] g, h); sub #(5.0) u(a, g); assign h = a + 3; endmodule
