module sx1(input [7:0] x, output signed [3:0] o, output [7:0] p); assign o = x[3:0]; assign p = x; endmodule
module nn(input a, input [1:0] b, output o, output [1:0] q); assign o = ~a; assign q = b + a; endmodule
module ap(input logic [3:0] m [3:0], output logic [3:0] n [0:3]); assign n = m; endmodule
module t_o6(input signed [3:0] a, output [7:0] y, z, output signed [7:0] w); function [7:0] f(input [7:0] x); f = x; endfunction function signed [3:0] g(input signed [3:0] x); g = x; endfunction assign y = f(a); assign z = g(a) + 8'd0; assign w = g(a); endmodule //S a=9 //O y,z,w //W f9 09 f9
