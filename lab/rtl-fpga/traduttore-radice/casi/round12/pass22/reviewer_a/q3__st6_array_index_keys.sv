// st6 array index keys
module t(input [7:0] a, b, output [31:0] g, h); logic [7:0] u [3:0]; assign u = '{1: a, 3: b, default: 8'h11}; assign g = {u[3], u[2], u[1], u[0]}; assign h = {b,8'h11,a,8'h11}; endmodule
