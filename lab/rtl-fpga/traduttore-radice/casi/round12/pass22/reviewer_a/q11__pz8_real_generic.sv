// pz8 real generic
module sub #(parameter real R = 1.0)(input [7:0] a, output [15:0] o); localparam int N = R * 10; assign o = a + N; endmodule
module t(input [7:0] a, output [15:0] g, h); sub #(2.55) u(a, g); assign h = a + 26; endmodule
