module sg #(parameter signed V = 5)(input signed [7:0] a, output y); assign y = a > V; endmodule
module di(input clk, input [7:0] x, output o); sg #(.V(8'd200)) u(x, o); endmodule
module rl #(parameter R = 2)(input [7:0] a, output [7:0] y); localparam integer K = R * 2; assign y = a + K; endmodule
module dj(input clk, input [7:0] x, output [7:0] o); rl #(.R(2.5)) u(x, o); endmodule
module rm_ #(parameter R = 2)(input [7:0] a, output [7:0] y); localparam integer K = 5 / R; assign y = a + K; endmodule
module dk(input clk, input [7:0] x, output [7:0] o); rm_ #(.R(2.0)) u(x, o); endmodule
