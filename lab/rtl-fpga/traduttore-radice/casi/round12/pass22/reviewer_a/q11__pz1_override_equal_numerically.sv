// pz1 override equal numerically but signed differs (untyped)
module sub #(parameter P = 1)(input [7:0] a, output [15:0] o, output m); assign o = {4'd1, P}; assign m = P * 0 - 1 < 0; endmodule
module t(input [7:0] a, output [15:0] g, h, output g1, h1); sub #(1'b1) u(a, g, g1); assign h = 5'b00011; assign h1 = 0; endmodule
