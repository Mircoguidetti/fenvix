module sx1(input [7:0] x, output signed [3:0] o, output [7:0] p); assign o = x[3:0]; assign p = x; endmodule
module nn(input a, input [1:0] b, output o, output [1:0] q); assign o = ~a; assign q = b + a; endmodule
module ap(input logic [3:0] m [3:0], output logic [3:0] n [0:3]); assign n = m; endmodule
module t_o3(input [15:0] v, output [15:0] y, z); logic [3:0] a [3:0]; logic [3:0] b [0:3]; logic [3:0] c [0:3]; assign {a[3], a[2], a[1], a[0]} = v; assign b = a; ap u(.m(b), .n(c)); assign y = {b[0], b[1], b[2], b[3]}; assign z = {c[0], c[1], c[2], c[3]}; endmodule //S v=4660 //O y,z //W 1234 1234 (left to left)
