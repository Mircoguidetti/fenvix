// st5 array pattern replic
module t(input [7:0] a, b, output [31:0] g, h); logic [7:0] u [4]; assign u = '{2{a, b}}; assign g = {u[0], u[1], u[2], u[3]}; assign h = {a,b,a,b}; endmodule
