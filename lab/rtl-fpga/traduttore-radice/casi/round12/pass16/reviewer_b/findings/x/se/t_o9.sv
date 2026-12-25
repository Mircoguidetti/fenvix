module sx1(input [7:0] x, output signed [3:0] o, output [7:0] p); assign o = x[3:0]; assign p = x; endmodule
module nn(input a, input [1:0] b, output o, output [1:0] q); assign o = ~a; assign q = b + a; endmodule
module ap(input logic [3:0] m [3:0], output logic [3:0] n [0:3]); assign n = m; endmodule
module t_o9(input [3:0] a, output [7:0] y, z); wire signed [1:0][3:0] p = {a, a}; assign y = p[1]; assign z = p >>> 1; endmodule //S a=9 //O y,z //W 09 (elements unsigned) ; p signed 10011001>>>1 = 11001100 cc
