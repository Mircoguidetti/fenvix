module sx1(input [7:0] x, output signed [3:0] o, output [7:0] p); assign o = x[3:0]; assign p = x; endmodule
module nn(input a, input [1:0] b, output o, output [1:0] q); assign o = ~a; assign q = b + a; endmodule
module ap(input logic [3:0] m [3:0], output logic [3:0] n [0:3]); assign n = m; endmodule
module t_o5(input [15:0] v, output [15:0] y, z, w); logic [3:0] a [0:3]; logic [7:0] b [2]; assign a = '{v[3:0], v[7:4], v[11:8], v[15:12]}; assign y = {>>{a}}; assign z = {<<4{a}}; assign b = '{v[7:0], v[15:8]}; assign w = {<<{b}}; endmodule //S v=4660 //O y,z,w //W 4321 1234 ; stream b=3412 bitreversed=482c
