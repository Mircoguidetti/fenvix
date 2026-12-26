//# a3
module c #(parameter [0:7] P = 8'h81, parameter Q = 8'h2, parameter signed [3:0] R = -3)(output logic [31:0] o); localparam X = P[0:3], Y = P[1], Z = Q[1:0], W = R[2:0], V = R >>> 1, U = R / 2, T = Q - 3; assign o = {X, Y, Z, W, V[3:0], U[3:0], T}; endmodule
module t(input clk, input [7:0] a, output [95:0] o, output [7:0] p); c u(o[31:0]); c #(.P(8'hc3), .R(5)) v(o[63:32]); c #(8'h1f, 8'h1, 4'hf) w(o[95:64]); assign p = a; endmodule
