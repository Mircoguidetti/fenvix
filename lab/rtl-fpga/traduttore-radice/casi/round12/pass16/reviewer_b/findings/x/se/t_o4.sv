module sx1(input [7:0] x, output signed [3:0] o, output [7:0] p); assign o = x[3:0]; assign p = x; endmodule
module nn(input a, input [1:0] b, output o, output [1:0] q); assign o = ~a; assign q = b + a; endmodule
module ap(input logic [3:0] m [3:0], output logic [3:0] n [0:3]); assign n = m; endmodule
module t_o4(input [15:0] v, input [1:0] i, output [3:0] y, z, output [5:0] w); logic [0:3][3:0] p; logic [0:15] q; assign p = v; assign q = v; assign y = p[i]; assign z = q[i +: 4]; assign w = q[i + 4 -: 3]; endmodule //S v=4660,i=1 //O y,z,w //W 2 ; q=0001 0010 0011 0100 bits1..4=0010=2 ; bits 3..5 = 1 0 0=4
