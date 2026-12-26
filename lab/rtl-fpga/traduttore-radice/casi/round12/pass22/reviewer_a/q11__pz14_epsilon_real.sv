// pz14 epsilon real
module sub #(parameter real N = 1.0)(input [7:0] a, output [15:0] o); localparam int M = N > 1.0 ? 9 : 4; assign o = a + M; endmodule
module t(input [7:0] a, output [15:0] g, h); sub #(1.0000001) u(a, g); assign h = a + 9; endmodule
