module sx1(input [7:0] x, output signed [3:0] o, output [7:0] p); assign o = x[3:0]; assign p = x; endmodule
module nn(input a, input [1:0] b, output o, output [1:0] q); assign o = ~a; assign q = b + a; endmodule
module ap(input logic [3:0] m [3:0], output logic [3:0] n [0:3]); assign n = m; endmodule
module t_o8(input [3:0] a, output [7:0] y, z); typedef struct packed {logic signed [3:0] s; logic [3:0] u;} t; t q; assign q = {a, a}; assign y = q.s; assign z = q.s >>> 1; endmodule //S a=9 //O y,z //W f9 fc
