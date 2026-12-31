module g7 #(parameter signed [7:0] P = -5, parameter Q = 4'd12, parameter [3:0] R = 20)(input signed [7:0] a, output [15:0] y, z, w, output [31:0] v, u, output [7:0] t);
  localparam signed S = P >>> 1; localparam [7:0] T = P / 2; assign y = a + P, z = a * Q, w = R + a, v = S, u = Q - 13, t = T; endmodule
