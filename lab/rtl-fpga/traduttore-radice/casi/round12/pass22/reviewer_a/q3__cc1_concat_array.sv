// cc1 concat array
module t(input [7:0] a, b, output [31:0] g, h); logic [7:0] u [4]; logic [7:0] v [2]; assign v = '{a, b}; assign u = {v, a, 8'h1}; assign g = {u[0], u[1], u[2], u[3]}; assign h = {a,b,a,8'h1}; endmodule
